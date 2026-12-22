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

if ! node -v >/dev/null 2>&1; then
  T="Falta o Node.js, o programa que roda o VolktraEditor. Instalar agora?"
  if [ $SEM_TERMINAL -eq 1 ]; then
    # o instalador abre um terminal sozinho
    if command -v zenity >/dev/null 2>&1; then zenity --question --title="VolktraEditor" --text="$T" --width=420 2>/dev/null && exec bash "./Instalar VolktraEditor.sh" </dev/null
    elif command -v kdialog >/dev/null 2>&1; then kdialog --title "VolktraEditor" --yesno "$T" 2>/dev/null && exec bash "./Instalar VolktraEditor.sh" </dev/null
    else avisar "Falta o Node.js. Abra um terminal na pasta do VolktraEditor e rode ./\"Instalar VolktraEditor.sh\"."; fi
  else
    read -r -p " $T (S/N) " r; [[ "$r" =~ ^[sS] ]] && exec bash "./Instalar VolktraEditor.sh"
  fi
  exit 1
fi

# atualização que ficou pela metade ou biblioteca faltando: conserta mostrando o andamento e já abre o programa (sai com 10)
node motor/oficina.mjs --se-precisar --janela
[ $? -eq 10 ] && exit 0

# abre como programa: o servidor roda separado e fecha junto com a janela (registro em ~/.config/VolktraEditor/servidor.log)
node interface/servidor.mjs --janela
codigo=$?
if [ $codigo -ne 0 ]; then avisar "O VolktraEditor não abriu (código $codigo). Veja o registro em $DADOS/servidor.log"; exit $codigo; fi
[ $SEM_TERMINAL -eq 0 ] && echo " VolktraEditor aberto. Pode fechar este terminal."
exit 0
}
