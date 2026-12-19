#!/bin/bash
# VolktraEditor — abre o programa no Linux. O atalho "VolktraEditor" do menu de aplicativos (VolktraEditor.desktop)
# chama este arquivo com --sem-terminal; pelo terminal: ./"Abrir VolktraEditor.sh"
# Tudo dentro de { }: o bash lê o bloco inteiro antes de rodar, então a atualização pode trocar este arquivo sem quebrar nada.
[ -z "$BASH_VERSION" ] && exec bash "$0" "$@"
{
cd "$(dirname "$0")" || exit 1
export PATH="$HOME/.local/bin:$PATH"
SEM_TERMINAL=0; [ "$1" = "--sem-terminal" ] && SEM_TERMINAL=1
[ -t 1 ] || SEM_TERMINAL=1 # aberto sem terminal: os avisos saem numa janela
DADOS="${XDG_CONFIG_HOME:-$HOME/.config}/VolktraEditor"

avisar() {
  if [ $SEM_TERMINAL -eq 1 ]; then
    if command -v zenity >/dev/null 2>&1; then zenity --warning --title="VolktraEditor" --text="$1" --width=420 2>/dev/null
    elif command -v kdialog >/dev/null 2>&1; then kdialog --title "VolktraEditor" --sorry "$1" 2>/dev/null
    elif command -v notify-send >/dev/null 2>&1; then notify-send "VolktraEditor" "$1"
    fi
  else
    echo ""; echo " $1"; echo ""; read -n 1 -s -r -p " Aperte qualquer tecla para fechar..."; echo ""
  fi
}

if ! node -v >/dev/null 2>&1 || [ ! -d node_modules/ffmpeg-static ]; then
  avisar "O VolktraEditor ainda não foi instalado neste computador. Abra um terminal na pasta do VolktraEditor, rode ./\"Instalar VolktraEditor.sh\" e depois abra de novo."
  exit 1
fi

# atualização confirmada na tela que ainda não foi aplicada (ou que parou no meio): aplica antes de abrir
if [ -f "$DADOS/atualizacao/aplicar.json" ] || [ -f "$DADOS/atualizacao/aplicando.json" ]; then node motor/atualizar.mjs --aplicar; fi

# abre como programa: o servidor roda separado e fecha junto com a janela (registro em ~/.config/VolktraEditor/servidor.log)
node interface/servidor.mjs --janela
codigo=$?
if [ $codigo -ne 0 ]; then avisar "O VolktraEditor não abriu (código $codigo). Veja o registro em $DADOS/servidor.log"; exit $codigo; fi
[ $SEM_TERMINAL -eq 0 ] && echo " VolktraEditor aberto. Pode fechar este terminal."
exit 0
}
