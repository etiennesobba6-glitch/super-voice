#!/data/data/com.termux/files/usr/bin/bash
# Enregistreur de voix sensible pour Termux
# Usage :
#   ./enregistreur.sh demarrer [nom]     -> lance l'enregistrement
#   ./enregistreur.sh arreter [gain_dB] [rapide]  -> arrête, puis amplifie et nettoie
#   ./enregistreur.sh traiter fichier [gain_dB] [rapide]  -> traite un fichier existant
#   Par défaut le nettoyage du bruit est FORT (plus lent). Ajoute "rapide" pour un
#   traitement plus léger et beaucoup plus rapide (utile pour les longs enregistrements).
#   ./enregistreur.sh etat               -> indique si un enregistrement est en cours

DOSSIER="$HOME/enregistrements"
DERNIER="$DOSSIER/.dernier"
mkdir -p "$DOSSIER"

verifier() {
  for cmd in termux-microphone-record ffmpeg; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      echo "Manquant : $cmd"
      echo "Installe avec : pkg install termux-api ffmpeg"
      echo "(et l'application Termux:API depuis F-Droid)"
      exit 1
    fi
  done
}

demarrer() {
  nom="${1:-voix_$(date +%Y%m%d_%H%M%S)}"
  fichier="$DOSSIER/$nom.m4a"
  # -l 0 : pas de limite de durée, mono, 44,1 kHz, AAC haut débit
  termux-microphone-record -f "$fichier" -l 0 -e aac -b 128 -r 44100 -c 1
  echo "$fichier" > "$DERNIER"
  echo "Enregistrement en cours : $fichier"
  echo "Pour arrêter : ./enregistreur.sh arreter"
}

traiter() {
  entree="$1"
  gain="${2:-6}"   # gain supplémentaire en dB (6 = environ x2)
  mode="$3"        # "rapide" = nettoyage léger
  if [ ! -f "$entree" ]; then
    echo "Fichier introuvable : $entree"
    exit 1
  fi
  sortie="${entree%.m4a}_ok.m4a"
  # 1. highpass/lowpass : garde seulement la plage utile de la voix (100 Hz - 7,5 kHz)
  # 2. anlmdn  : réduction forte du bruit de fond (sauf en mode rapide)
  # 3. afftdn  : réduction du bruit résiduel (souffle)
  # 4. agate   : baisse le bruit dans les silences entre les phrases
  # 5. volume + acompressor : amplifie et remonte la voix basse
  # 6. loudnorm : normalise le volume final
  if [ "$mode" = "rapide" ]; then
    nettoyage="afftdn=nr=30:nf=-50:tn=1"
  else
    nettoyage="anlmdn=s=15:p=0.004:m=5,afftdn=nr=30:nf=-50:tn=1"
  fi
  echo "Traitement en cours (le mode fort peut prendre un moment)..."
  ffmpeg -y -loglevel error -i "$entree" \
    -af "highpass=f=100,lowpass=f=7500,${nettoyage},agate=threshold=0.01:ratio=3:attack=10:release=300:range=0.1,volume=${gain}dB,acompressor=threshold=-30dB:ratio=4:attack=5:release=100:makeup=6,loudnorm=I=-16:TP=-1.5:LRA=11" \
    -ar 44100 -c:a aac -b:a 128k "$sortie"
  echo "Fichier traité : $sortie"
}

arreter() {
  termux-microphone-record -q
  if [ -f "$DERNIER" ]; then
    traiter "$(cat "$DERNIER")" "$1" "$2"
  else
    echo "Aucun enregistrement récent trouvé."
  fi
}

etat() {
  termux-microphone-record -i
}

verifier
case "$1" in
  demarrer) demarrer "$2" ;;
  arreter)  arreter "$2" "$3" ;;
  traiter)  traiter "$2" "$3" "$4" ;;
  etat)     etat ;;
  *)
    echo "Usage : $0 {demarrer [nom] | arreter [gain_dB] [rapide] | traiter fichier [gain_dB] [rapide] | etat}"
    ;;
esac
