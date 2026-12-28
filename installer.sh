#!/bin/bash
# SK1 Bleu nuit : interface francaise pour l'ecran de la Two Trees SK1 (GPL-3.0)
#   bash installer.sh essai              verifie la machine, ne modifie pas l'ecran
#   bash installer.sh installer LKS.tft  installe (LKS.tft = VOTRE sauvegarde de l'ecran d'origine)
#   bash installer.sh retour             remet LKS.tft et l'ancien programme
# Ajouter --forcer a la fin pour continuer malgre un essai incomplet.
ICI="$(cd "$(dirname "$0")" && pwd)"; MOI="$ICI/$(basename "$0")"
QUI=${QUI:-$(id -un)}; D=${D:-$HOME/sk1-bleu-nuit}; PORT=${PORT:-/dev/ttyS1}; UNITES=${UNITES:-/etc/systemd/system}
PY="$D/.venv/bin/python"; LOG="$D/installation.log"; NEUF=sk1-bleu-nuit.service
CONNUS="makerbase-client.service mksclient.service mksclient-alt.service mksclient-amber.service sk1-tela.service"
stop() { echo "ARRET : $1"; exit 1; }

if [ "$1" = _travail ]; then            # en arriere-plan : continue meme si SSH coupe
  A=$(cat "$D/ancien.txt" 2>/dev/null)
  systemctl stop $NEUF $CONNUS 2>/dev/null; sleep 1
  if [ "$2" = retour ]; then T="$D/LKS.tft"; ON=$A; OFF=$NEUF; else T="$D/sk1-bleu-nuit.tft"; ON=$NEUF; OFF=$A; fi
  if ! "$PY" "$D/envoi.py" "$T" "$PORT"; then
    echo "Eteignez la SK1 30 secondes, rallumez, puis relancez la meme commande."
    echo FIN_ECHEC; exit 1
  fi
  sleep 6
  [ -n "$OFF" ] && systemctl disable "$OFF" 2>/dev/null
  if [ -z "$ON" ]; then echo "Ancien programme d'ecran inconnu : a relancer a la main."; echo FIN_OK; exit 0; fi
  systemctl enable "$ON"; systemctl start "$ON"; sleep 8
  if [ "$(systemctl is-active "$ON")" = active ]; then echo FIN_OK; else echo "$ON ne demarre pas."; echo FIN_ECHEC; fi
  exit 0
fi

MODE=$1; FORCER=0; for a in "$@"; do [ "$a" = --forcer ] && FORCER=1; done
case "$MODE" in essai|installer|retour) ;; *) sed -n '2,6p' "$MOI"; exit 1;; esac
[ "$(id -u)" = 0 ] && [ -z "$TEST" ] && stop "lancez ce script avec l'utilisateur de Klipper (souvent mks), sans sudo"
mkdir -p "$D"
if [ "$MODE" != retour ]; then
  if ! "$PY" -c "import serial, PIL" 2>/dev/null; then
    echo "Preparation de Python..."
    python3 -c "import sys; sys.exit(sys.version_info < (3, 7))" || stop "Python 3.7 ou plus recent necessaire"
    python3 -m venv "$D/.venv" || stop "installez python3-venv : sudo apt-get install python3-venv"
    "$PY" -m pip install -q --upgrade pip; "$PY" -m pip install -q "pyserial>=3.5,<4" "Pillow>=9" || stop "installation de pyserial et Pillow impossible"
  fi
  cp "$ICI"/programme/{sk1tela.py,layout.json,envoi.py} "$ICI/ecran/sk1-bleu-nuit.tft" "$D/" || stop "fichiers du depot incomplets"
  "$PY" "$D/sk1tela.py" --essai --port "$PORT"; R=$?
  [ "$MODE" = essai ] && exit $R
  [ $R = 0 ] || [ $FORCER = 1 ] || stop "corrigez les lignes ECHEC, ou ajoutez --forcer si vous savez ce que vous faites"
  L=$2
  if [ -f "$L" ]; then
    # en-tete : modele d'ecran, resolution et taille annoncee identiques a ceux attendus
    "$PY" - "$L" "$D/sk1-bleu-nuit.tft" <<'P' || stop "$L n'est pas une sauvegarde valable pour cet ecran"
import sys
a, b = (open(f, "rb").read() for f in sys.argv[1:3])
ok = a != b and len(a) > 200 and a[0x2e:0x34] == b[0x2e:0x34] and a[0x0c:0x14] == b[0x0c:0x14] \
    and int.from_bytes(a[0x3c:0x40], "little") == len(a)
sys.exit(not ok)
P
    cp "$L" "$D/LKS.tft"
  fi
fi
[ -f "$D/LKS.tft" ] || stop "indiquez votre sauvegarde de l'ecran d'origine : bash installer.sh installer /chemin/LKS.tft"
ETAT=$(curl -s -m 5 "http://127.0.0.1:7125/printer/objects/query?print_stats" | grep -oE '"state": *"[a-z]+"' | head -1 | grep -oE '[a-z]+"$' | tr -d '"')
case "$ETAT" in printing|paused) stop "une impression est en cours";; esac
echo; echo "ATTENTION : l'ecran va etre reecrit. Risque d'ecran inutilisable, a vos risques."
echo "Chauffes coupees, aucune impression, et NE COUPEZ PAS LE COURANT pendant l'envoi."
read -r -p "Tapez OUI pour continuer : " REP; [ "$REP" = OUI ] || stop "rien n'a ete modifie"
if [ "$MODE" = installer ]; then
  if [ ! -f "$D/ancien.txt" ]; then
    for s in $CONNUS; do [ "$(systemctl is-active $s)" = active ] && echo $s > "$D/ancien.txt" && break; done
  fi
  G=""; for g in dialout tty netdev; do getent group $g >/dev/null && G="$G $g"; done
  sudo tee "$UNITES/$NEUF" >/dev/null <<U || stop "droits administrateur necessaires"
[Unit]
Description=Ecran Bleu nuit de la SK1
After=moonraker.service
Conflicts=$CONNUS
[Service]
User=$QUI
SupplementaryGroups=$G
WorkingDirectory=$D
ExecStart=$PY -u $D/sk1tela.py --port $PORT
Restart=always
RestartSec=3
[Install]
WantedBy=multi-user.target
U
  sudo systemctl daemon-reload
fi
sudo -v || stop "droits administrateur necessaires"
sync; : > "$LOG"
sudo env D="$D" PORT="$PORT" nohup setsid bash "$MOI" _travail $MODE >> "$LOG" 2>&1 < /dev/null &
tail -n +1 -f "$LOG" & T=$!
while ! grep -q "^FIN_" "$LOG"; do sleep 1; done
sleep 1; kill $T 2>/dev/null
grep -q "^FIN_OK" "$LOG" && echo "TERMINE : $MODE OK" || echo "ECHEC : voir ci-dessus"
