#!/data/data/com.termux/files/usr/bin/bash
# Enregistreur de voix sensible pour Termux
# Usage :
#   ./enregistreur.sh demarrer [nom]     -> lance l'enregistrement
#   ./enregistreur.sh arreter [gain_dB]  -> arrête, puis amplifie et nettoie
#   ./enregistreur.sh traiter fichier [gain_dB]  -> traite un fichier existant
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
  if [ ! -f "$entree" ]; then
    echo "Fichier introuvable : $entree"
    exit 1
  fi
  sortie="${entree%.m4a}_ok.m4a"
  # 1. highpass : enlève les grondements graves (< 80 Hz)
  # 2. afftdn   : réduit le bruit de fond
  # 3. volume   : gain supplémentaire
  # 4. acompressor : remonte les passages faibles (voix basse)
  # 5. loudnorm : normalise le volume final
  ffmpeg -y -loglevel error -i "$entree" \
    -af "highpass=f=80,afftdn=nf=-25,volume=${gain}dB,acompressor=threshold=-30dB:ratio=4:attack=5:release=100:makeup=6,loudnorm=I=-16:TP=-1.5:LRA=11" \
    -c:a aac -b:a 128k "$sortie"
  echo "Fichier traité : $sortie"
}

arreter() {
  termux-microphone-record -q
  if [ -f "$DERNIER" ]; then
    traiter "$(cat "$DERNIER")" "$1"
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
  arreter)  arreter "$2" ;;
  traiter)  traiter "$2" "$3" ;;
  etat)     etat ;;
  *)
    echo "Usage : $0 {demarrer [nom] | arreter [gain_dB] | traiter fichier [gain_dB] | etat}"
    ;;
esac
