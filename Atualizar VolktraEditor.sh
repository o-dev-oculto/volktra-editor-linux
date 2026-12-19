#!/bin/bash
# VolktraEditor — atualizar (Linux; no terminal: ./"Atualizar VolktraEditor.sh"). Duas formas de usar:
#  - no pacote NOVO que você extraiu: pergunta onde está o VolktraEditor que você já usa e atualiza ele (seus vídeos ficam);
#  - na pasta do VolktraEditor instalado: busca a versão nova no GitHub (git, se a pasta foi clonada; senão o .zip) e atualiza.
# Tudo dentro de { }: o bash lê o bloco inteiro antes de rodar, então a atualização pode trocar este arquivo sem quebrar nada.
[ -z "$BASH_VERSION" ] && exec bash "$0" "$@"
{
cd "$(dirname "$0")" || exit 1
export PATH="$HOME/.local/bin:$PATH"
# aberto sem terminal (dois cliques / "Executar como programa"): abre um terminal para mostrar o andamento e fazer as perguntas
if [ ! -t 0 ] && [ "$1" != "--no-terminal" ]; then
  EU="$(pwd)/$(basename "$0")"
  for t in gnome-terminal konsole xfce4-terminal mate-terminal ptyxis kgx tilix x-terminal-emulator xterm; do
    command -v "$t" >/dev/null 2>&1 || continue
    case "$t" in
      gnome-terminal|ptyxis|kgx|tilix) "$t" -- bash "$EU" --no-terminal & ;;
      xfce4-terminal|mate-terminal) "$t" -x bash "$EU" --no-terminal & ;;
      *) "$t" -e bash "$EU" --no-terminal & ;;
    esac
    exit 0
  done
  # sem terminal conhecido: segue assim mesmo (as perguntas ficam com a resposta padrão)
fi
printf '\033]0;Atualizar VolktraEditor\007'
if ! node -v >/dev/null 2>&1; then
  echo ""
  echo " O Node.js não está instalado. Rode primeiro o \"Instalar VolktraEditor.sh\" da pasta do VolktraEditor."
  read -n 1 -s -r -p " Aperte qualquer tecla para fechar..."; echo ""
  exit 1
fi
node motor/atualizar.mjs --assistente
echo ""
read -n 1 -s -r -p " Aperte qualquer tecla para fechar..."; echo ""
exit 0
}
