#!/bin/bash
# SK1 Bleu nuit : interface francaise pour l'ecran de la Two Trees SK1 (GPL-3.0)
#   bash installer.sh essai              verifie la machine, ne modifie pas l'ecran
#   bash installer.sh installer LKS.tft  installe (LKS.tft = VOTRE sauvegarde de l'ecran d'origine)
#   bash installer.sh retour             remet LKS.tft et l'ancien programme
# Options, a la fin : --langue fr|en|pt (fr par defaut)   --forcer (continuer malgre un essai incomplet)
# English:   bash installer.sh installer LKS.tft --langue en
# Portugues: bash installer.sh installer LKS.tft --langue pt
ICI="$(cd "$(dirname "$0")" && pwd)"; MOI="$ICI/$(basename "$0")"
QUI=${QUI:-$(id -un)}; D=${D:-$HOME/sk1-bleu-nuit}; PORT=${PORT:-/dev/ttyS1}; UNITES=${UNITES:-/etc/systemd/system}
PY="$D/.venv/bin/python"; LOG="$D/installation.log"; NEUF=sk1-bleu-nuit.service
CONNUS="makerbase-client.service mksclient.service mksclient-alt.service mksclient-amber.service sk1-tela.service"
LG=fr; P=""; for a in "$@"; do [ "$P" = --langue ] && LG=$a; P=$a; done
t() { case $LG in en) echo "$2";; pt) echo "$3";; *) echo "$1";; esac; }     # francais, anglais, portugais
stop() { echo "$(t ARRET STOPPED PARADO) : $1"; exit 1; }

if [ "$1" = _travail ]; then            # en arriere-plan : continue meme si SSH coupe
  A=$(cat "$D/ancien.txt" 2>/dev/null)
  systemctl stop $NEUF $CONNUS 2>/dev/null; sleep 1
  if [ "$2" = retour ]; then T="$D/LKS.tft"; ON=$A; OFF=$NEUF; else T="$D/sk1-bleu-nuit.tft"; ON=$NEUF; OFF=$A; fi
  if ! "$PY" "$D/envoi.py" "$T" "$PORT"; then
    echo "$(t "Eteignez la SK1 30 secondes, rallumez, puis relancez la meme commande." "Turn the SK1 off for 30 seconds, turn it on, then run the same command again." "Desligue a SK1 por 30 segundos, ligue e execute o mesmo comando de novo.")"
    echo FIN_ECHEC; exit 1
  fi
  sleep 6
  [ -n "$OFF" ] && systemctl disable "$OFF" 2>/dev/null
  if [ -z "$ON" ]; then echo "$(t "Ancien programme d'ecran inconnu : a relancer a la main." "Previous screen program unknown: restart it yourself." "Programa de tela anterior desconhecido: reinicie manualmente.")"; echo FIN_OK; exit 0; fi
  systemctl enable "$ON"; systemctl start "$ON"; sleep 8
  if [ "$(systemctl is-active "$ON")" = active ]; then echo FIN_OK; else echo "$ON ne demarre pas."; echo FIN_ECHEC; fi
  exit 0
fi

MODE=$1; FORCER=0; for a in "$@"; do [ "$a" = --forcer ] && FORCER=1; done
case "$LG" in fr) SRC="$ICI/programme"; TFT="$ICI/ecran/sk1-bleu-nuit.tft";;
  en|pt) SRC="$ICI/langues/$LG"; TFT="$ICI/ecran/sk1-bleu-nuit-$LG.tft";; *) stop "--langue fr, en, pt";; esac
case "$MODE" in essai|installer|retour) ;; *) sed -n '2,8p' "$MOI"; exit 1;; esac
[ "$(id -u)" = 0 ] && [ -z "$TEST" ] && stop "$(t "lancez ce script avec l'utilisateur de Klipper (souvent mks), sans sudo" "run this script as the Klipper user (usually mks), without sudo" "execute com o usuario do Klipper (geralmente mks), sem sudo")"
mkdir -p "$D"
if [ "$MODE" != retour ]; then
  if ! "$PY" -c "import serial, PIL" 2>/dev/null; then
    echo "$(t "Preparation de Python..." "Preparing Python..." "Preparando o Python...")"
    python3 -c "import sys; sys.exit(sys.version_info < (3, 7))" || stop "$(t "Python 3.7 ou plus recent necessaire" "Python 3.7 or newer required" "Python 3.7 ou mais recente necessario")"
    python3 -m venv "$D/.venv" || stop "$(t "installez python3-venv : sudo apt-get install python3-venv" "install python3-venv: sudo apt-get install python3-venv" "instale python3-venv: sudo apt-get install python3-venv")"
    "$PY" -m pip install -q --upgrade pip; "$PY" -m pip install -q "pyserial>=3.5,<4" "Pillow>=9" || stop "$(t "installation de pyserial et Pillow impossible" "cannot install pyserial and Pillow" "nao foi possivel instalar pyserial e Pillow")"
  fi
  [ -f "$TFT" ] && cp "$SRC"/{sk1tela.py,layout.json,envoi.py} "$D/" && cp "$TFT" "$D/sk1-bleu-nuit.tft" || stop "$(t "fichiers du depot incomplets" "repository files are incomplete" "arquivos do repositorio incompletos")"
  "$PY" "$D/sk1tela.py" --essai --port "$PORT"; R=$?
  [ "$MODE" = essai ] && exit $R
  [ $R = 0 ] || [ $FORCER = 1 ] || stop "$(t "corrigez les lignes ECHEC, ou ajoutez --forcer si vous savez ce que vous faites" "fix the FAIL lines, or add --forcer if you know what you are doing" "corrija as linhas FALHA, ou use --forcer se souber o que esta fazendo")"
  L=$2
  if [ -f "$L" ]; then
    # en-tete : modele d'ecran, resolution et taille annoncee identiques a ceux attendus
    "$PY" - "$L" "$D/sk1-bleu-nuit.tft" <<'P' || stop "$(t "$L n'est pas une sauvegarde valable pour cet ecran" "$L is not a valid backup for this screen" "$L nao e um backup valido para esta tela")"
import sys
a, b = (open(f, "rb").read() for f in sys.argv[1:3])
ok = a != b and len(a) > 200 and a[0x2e:0x34] == b[0x2e:0x34] and a[0x0c:0x14] == b[0x0c:0x14] \
    and int.from_bytes(a[0x3c:0x40], "little") == len(a)
sys.exit(not ok)
P
    cp "$L" "$D/LKS.tft"
  fi
fi
[ -f "$D/LKS.tft" ] || stop "$(t "indiquez votre sauvegarde de l'ecran d'origine : bash installer.sh installer /chemin/LKS.tft" "give your backup of the original screen: bash installer.sh installer /path/LKS.tft" "informe o backup da tela original: bash installer.sh installer /caminho/LKS.tft")"
ETAT=$(curl -s -m 5 "http://127.0.0.1:7125/printer/objects/query?print_stats" | grep -oE '"state": *"[a-z]+"' | head -1 | grep -oE '[a-z]+"$' | tr -d '"')
case "$ETAT" in printing|paused) stop "$(t "une impression est en cours" "a print is running" "ha uma impressao em andamento")";; esac
echo; echo "$(t "ATTENTION : l'ecran va etre reecrit. Risque d'ecran inutilisable, a vos risques." "WARNING: the screen will be rewritten. It may become unusable. At your own risk." "ATENCAO: a tela sera regravada e pode ficar inutilizavel. Por sua conta e risco.")"
echo "$(t "Chauffes coupees, aucune impression, et NE COUPEZ PAS LE COURANT pendant l'envoi." "Heaters off, no print running, and DO NOT CUT THE POWER during the upload." "Aquecimento desligado, sem impressao, e NAO CORTE A ENERGIA durante o envio.")"
read -r -p "$(t "Tapez OUI pour continuer" "Type YES to continue" "Digite SIM para continuar") : " REP; [ "$REP" = "$(t OUI YES SIM)" ] || stop "$(t "rien n'a ete modifie" "nothing was changed" "nada foi alterado")"
if [ "$MODE" = installer ]; then
  if [ ! -f "$D/ancien.txt" ]; then
    for s in $CONNUS; do [ "$(systemctl is-active $s)" = active ] && echo $s > "$D/ancien.txt" && break; done
  fi
  G=""; for g in dialout tty netdev; do getent group $g >/dev/null && G="$G $g"; done
  sudo tee "$UNITES/$NEUF" >/dev/null <<U || stop "$(t "droits administrateur necessaires" "administrator rights required" "direitos de administrador necessarios")"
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
sudo -v || stop "$(t "droits administrateur necessaires" "administrator rights required" "direitos de administrador necessarios")"
sync; : > "$LOG"
sudo env D="$D" PORT="$PORT" nohup setsid bash "$MOI" _travail $MODE --langue $LG >> "$LOG" 2>&1 < /dev/null &
tail -n +1 -f "$LOG" & T=$!
while ! grep -q "^FIN_" "$LOG"; do sleep 1; done
sleep 1; kill $T 2>/dev/null
grep -q "^FIN_OK" "$LOG" && echo "$(t TERMINE DONE CONCLUIDO) : $MODE OK" || echo "$(t "ECHEC : voir ci-dessus" "FAILED: see above" "FALHA: veja acima")"
