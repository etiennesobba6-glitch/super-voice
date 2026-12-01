# Super Voice

Super Voice est un script pour Termux qui enregistre ta voix avec le téléphone, puis l'amplifie et la nettoie automatiquement. Utile pour faire des tutoriels en parlant doucement, à 1-2 m du téléphone.

## Installation

1. Installe **Termux** et **Termux:API** depuis F-Droid.
2. Donne la permission **Micro** à Termux:API (Paramètres Android > Applications).
3. Dans Termux :

```bash
pkg update
pkg install termux-api ffmpeg git
git clone https://github.com/etiennesobba6-glitch/super-voice.git
cd super-voice
chmod +x enregistreur.sh
```

## Utilisation

```bash
./enregistreur.sh demarrer mon_tuto     # commence l'enregistrement
./enregistreur.sh arreter               # arrête + amplifie + nettoie
./enregistreur.sh arreter 10            # même chose avec +10 dB de gain
./enregistreur.sh traiter fichier.m4a   # traite un fichier existant
./enregistreur.sh etat                  # enregistrement en cours ?
```

Les fichiers sont dans `~/enregistrements/` (`xxx.m4a` brut, `xxx_ok.m4a` traité).

## Conseils pour une voix basse

- Place le téléphone à 1 m ou moins, micro tourné vers toi.
- Choisis une pièce calme (ventilateur et générateur éteints).
- Gain conseillé : 6 dB par défaut, 10 à 12 dB si la voix est très faible. Au-delà, le bruit de fond devient gênant.
- Un petit micro-cravate branché au téléphone donne un meilleur résultat que n'importe quel traitement logiciel.

## Envoyer Super Voice sur GitHub

```bash
git add enregistreur.sh README.md
git commit -m "Ajout de Super Voice"
git push
```
