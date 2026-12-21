#!/bin/bash
# VolktraEditor — instalação no Linux. No terminal, dentro da pasta do VolktraEditor:  ./"Instalar VolktraEditor.sh"
# (ou no gerenciador de arquivos: botão direito > "Executar como programa": ele abre um terminal sozinho).
# Pode rodar de novo quando quiser: só instala o que faltar.
# Tudo dentro de { }: o bash lê o bloco inteiro antes de rodar, então uma atualização pode trocar este arquivo sem quebrar nada.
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
printf '\033]0;Instalar VolktraEditor\007'

pausar() { echo ""; read -n 1 -s -r -p " Aperte qualquer tecla para fechar..."; echo ""; }
erro() { echo ""; echo " A instalação não terminou. Veja a mensagem acima."; pausar; exit 1; }
sim() { local r; read -r -p " $1 (S/N) " r; [[ "$r" =~ ^[sS] ]]; }
tem() { command -v "$1" >/dev/null 2>&1; }

echo ""
echo " =========================================================="
echo "    VolktraEditor - instalação (Linux)"
echo " =========================================================="
echo "   Pode rodar de novo quando quiser: só instala o que faltar."
echo ""

if ! tem curl; then
  echo " Falta o \"curl\" (baixa os arquivos da instalação). Instale pelo gerenciador de pacotes da sua distribuição"
  echo " (ex.: sudo apt install curl  ·  sudo dnf install curl  ·  sudo pacman -S curl) e rode este instalador de novo."
  erro
fi

# ---------------------------------------------------------------- gerenciador de pacotes da distribuição
PM=""
if tem apt-get; then PM=apt; elif tem dnf; then PM=dnf; elif tem pacman; then PM=pacman; elif tem zypper; then PM=zypper; fi
# nome do pacote de cada programa em cada distribuição
pacote() {
  case "$PM:$1" in
    apt:secret-tool) echo libsecret-tools ;;  apt:gio) echo libglib2.0-bin ;;
    dnf:secret-tool|pacman:secret-tool) echo libsecret ;;  zypper:secret-tool) echo libsecret-tools ;;
    dnf:gio|pacman:gio) echo glib2 ;;  zypper:gio) echo glib2-tools ;;
    *:xdg-open) echo xdg-utils ;;
    *) echo "$1" ;;
  esac
}
instalar_pacotes() {
  case "$PM" in
    apt) sudo apt-get update && sudo apt-get install -y "$@" ;;
    dnf) sudo dnf install -y "$@" ;;
    pacman) sudo pacman -S --needed --noconfirm "$@" ;;
    zypper) sudo zypper install -y "$@" ;;
    *) return 1 ;;
  esac
}

# ---------------------------------------------------------------- Node.js
# O Node das distribuições costuma ser antigo (o Ubuntu 24.04 traz o 18). O VolktraEditor usa o Node.js LTS oficial,
# instalado só para o seu usuário (sem senha) em ~/.local/share/VolktraEditor/node, com atalhos em ~/.local/bin.
PASTA_NODE="${XDG_DATA_HOME:-$HOME/.local/share}/VolktraEditor/node"
instalar_node() {
  local ARQ
  case "$(uname -m)" in
    x86_64|amd64) ARQ=x64 ;;
    aarch64|arm64) ARQ=arm64 ;;
    *) echo " Este processador ($(uname -m)) não tem o Node.js oficial pronto. Instale o Node.js 22 ou mais novo pela sua distribuição."; return 1 ;;
  esac
  # a versão LTS mais nova, lida da lista oficial (a lista vem da mais nova para a mais antiga)
  local V NOME TMP
  V=$(curl -fsSL https://nodejs.org/dist/index.json | tr '{' '\n' | grep -v '"lts":false' | grep -o '"version":"v[0-9.]*"' | head -1 | cut -d'"' -f4)
  if [ -z "$V" ]; then echo " Não consegui ver a versão do Node.js (sem internet?)."; return 1; fi
  NOME="node-$V-linux-$ARQ"
  TMP=$(mktemp -d) || return 1
  echo " Baixando o Node.js $V..."
  if ! curl -fL --progress-bar -o "$TMP/$NOME.tar.gz" "https://nodejs.org/dist/$V/$NOME.tar.gz" \
     || ! curl -fsSL -o "$TMP/SHASUMS256.txt" "https://nodejs.org/dist/$V/SHASUMS256.txt"; then
    rm -rf "$TMP"; echo " O download falhou (confira a internet)."; return 1
  fi
  if ! (cd "$TMP" && grep " $NOME.tar.gz\$" SHASUMS256.txt | sha256sum -c --status -); then
    rm -rf "$TMP"; echo " O arquivo baixado do Node.js veio corrompido. Rode o instalador de novo."; return 1
  fi
  rm -rf "$PASTA_NODE.novo" && mkdir -p "$PASTA_NODE.novo" \
    && tar -xzf "$TMP/$NOME.tar.gz" -C "$PASTA_NODE.novo" --strip-components=1 \
    && rm -rf "$PASTA_NODE" && mv "$PASTA_NODE.novo" "$PASTA_NODE" || { rm -rf "$TMP"; return 1; }
  rm -rf "$TMP"
  mkdir -p "$HOME/.local/bin"
  for b in node npm npx; do ln -sf "$PASTA_NODE/bin/$b" "$HOME/.local/bin/$b"; done
  hash -r
}
node_maior() { node -p "process.versions.node.split('.')[0]" 2>/dev/null || echo 0; }

if ! tem node || [ "$(node_maior)" -lt 20 ]; then
  if tem node; then echo " O Node.js deste computador é antigo (versão $(node_maior)); o VolktraEditor precisa do 20 ou mais novo."
  else echo " Falta o Node.js (o programa que roda o VolktraEditor)."; fi
  if sim "Baixar o Node.js LTS oficial agora (só para o seu usuário, não pede senha)?"; then instalar_node || erro; fi
  if ! tem node || [ "$(node_maior)" -lt 20 ]; then
    echo ""
    echo " Instale o Node.js LTS (https://nodejs.org) e rode este instalador de novo."
    xdg-open "https://nodejs.org/pt/download" >/dev/null 2>&1 &
    pausar; exit 1
  fi
  echo " Node.js $(node -v) instalado. Continuando..."
  echo ""
fi

# ---------------------------------------------------------------- programas do sistema
# zenity: janelas de escolher arquivo/pasta · secret-tool: guarda as senhas (YouTube, banco de mídia) no chaveiro do sistema
# gio: manda para a Lixeira · xdg-open: abre pastas, vídeos e endereços
FALTAM=()
tem zenity || tem kdialog || FALTAM+=("$(pacote zenity)")
tem secret-tool || FALTAM+=("$(pacote secret-tool)")
tem gio || FALTAM+=("$(pacote gio)")
tem xdg-open || FALTAM+=("$(pacote xdg-open)")
if [ ${#FALTAM[@]} -gt 0 ]; then
  echo " Faltam programas do sistema que o VolktraEditor usa: ${FALTAM[*]}"
  echo " (janela de escolher arquivos, cofre de senhas, Lixeira, abrir pastas)."
  if [ -n "$PM" ] && sim "Instalar agora? (vai pedir a sua senha; ela não aparece enquanto você digita)"; then
    instalar_pacotes "${FALTAM[@]}" || echo " Não consegui instalar tudo. O VolktraEditor abre assim mesmo; essas partes podem não funcionar."
  else
    echo " Sem eles o VolktraEditor abre, mas essas partes podem não funcionar. Para instalar depois: ${FALTAM[*]}"
  fi
  echo ""
fi

# ---------------------------------------------------------------- fontes da Microsoft (Arial Black e Impact)
# A legenda padrão usa a Arial Black. Ela não vem no Linux: no Ubuntu/Debian há o pacote ttf-mscorefonts-installer
# (baixa as fontes do site da Microsoft e pede para aceitar a licença dela). Sem ela, a legenda usa a Montserrat Black (livre).
tem_arial_black() {
  if tem fc-list; then fc-list 2>/dev/null | grep -qi "arial black"; return; fi
  ls /usr/share/fonts/truetype/msttcorefonts/ 2>/dev/null | grep -qi "arial_black\|ariblk"
}
if [ -f fontes/ariblk.ttf ] || tem_arial_black; then :
elif [ "$PM" = apt ]; then
  echo " A legenda padrão do VolktraEditor usa a fonte Arial Black, que é da Microsoft e não vem no Linux."
  echo " O pacote ttf-mscorefonts-installer instala ela (e a Impact); ele mostra a licença da Microsoft para você aceitar."
  echo " Se preferir não instalar, a legenda usa a Montserrat Black (parecida, livre)."
  if sim "Instalar as fontes da Microsoft agora? (vai pedir a sua senha)"; then
    instalar_pacotes ttf-mscorefonts-installer && tem fc-cache && fc-cache -f >/dev/null 2>&1
  fi
  echo ""
fi

# ---------------------------------------------------------------- bibliotecas
echo " [1/3] Instalando as bibliotecas (ffmpeg, Whisper, Playwright)..."
if [ -f package-lock.json ]; then npm ci --no-audit --no-fund --loglevel=error; else npm install --no-audit --no-fund --loglevel=error; fi
if [ $? -ne 0 ]; then
  echo ""
  echo " Não consegui instalar as bibliotecas. Confira a internet e tente de novo."
  erro
fi
# os atalhos .sh precisam da permissão de "executável" (alguns programas de extrair .zip não guardam)
chmod +x ./*.sh exemplos/*/*.sh 2>/dev/null

# navegador que desenha os vídeos animados e tutoriais: o Google Chrome é o melhor. Sem ele, o Playwright baixa o Chromium,
# que precisa de algumas bibliotecas do sistema (no Ubuntu/Debian o próprio Playwright instala).
if ! tem google-chrome && ! tem google-chrome-stable && ! tem microsoft-edge; then
  echo ""
  echo " Não achei o Google Chrome. Ele desenha os vídeos animados e tutoriais (e abre o VolktraEditor como programa)."
  echo " Recomendado: instale o Google Chrome (https://www.google.com/chrome). Sem ele, o VolktraEditor usa o Chromium."
  if [ "$PM" = apt ] && sim "Instalar as bibliotecas do sistema que o Chromium precisa? (vai pedir a sua senha)"; then
    sudo env "PATH=$PATH" npx playwright install-deps chromium || echo " Não consegui instalar as bibliotecas do Chromium."
  fi
fi

# ---------------------------------------------------------------- assistente de IA (quem monta a edição)
echo ""
echo " [2/3] Assistente de IA (é ele que monta a edição dos vídeos)"
echo ""
echo "    1 - Claude Code  (Anthropic)  - conta Claude Pro ou Max   [recomendado]"
echo "    2 - Codex        (OpenAI)     - conta ChatGPT"
echo "    3 - Antigravity  (Google)     - conta Google"
echo "    4 - Gemini CLI   (Google)     - conta Google"
echo "    5 - Pular (escolho depois, no programa)"
echo ""
IA=""
while :; do
  read -r -p " Qual IA você quer usar? Digite o número: " r || r=5   # sem terminal = pula
  case "$r" in
    1) IA=claude; IA_CMD=claude; IA_NOME="Claude Code"; IA_ENTRAR="claude auth login" ;;
    2) IA=codex; IA_CMD=codex; IA_NOME="Codex"; IA_ENTRAR="codex login" ;;
    3) IA=antigravity; IA_CMD=agy; IA_NOME="Antigravity"; IA_ENTRAR="agy login" ;;
    4) IA=gemini; IA_CMD=gemini; IA_NOME="Gemini CLI"; IA_ENTRAR="gemini" ;;
    5) ;;
    *) echo " Digite um número de 1 a 5."; continue ;;
  esac
  break
done
if [ -n "$IA" ]; then
  # tudo vai para ~/.local/bin, sem pedir senha (Claude Code e Antigravity: instalador oficial; Codex e Gemini CLI: npm do usuário)
  if command -v "$IA_CMD" >/dev/null 2>&1; then
    echo " $IA_NOME já está instalado."
  elif sim "O $IA_NOME não está instalado. Instalar agora (instalador oficial)?"; then
    case "$IA" in
      claude) curl -fsSL https://claude.ai/install.sh | bash ;;
      antigravity) curl -fsSL https://antigravity.google/cli/install.sh | bash ;;
      codex) npm install -g --prefix "$HOME/.local" @openai/codex --no-audit --no-fund --loglevel=error ;;
      gemini) npm install -g --prefix "$HOME/.local" @google/gemini-cli --no-audit --no-fund --loglevel=error ;;
    esac
    hash -r
  fi
  if command -v "$IA_CMD" >/dev/null 2>&1; then
    # entrar na conta: já conectado = só avisa; senão abre o login da própria IA (navegador) e confere de novo
    node motor/entrar-ia.mjs --ia "$IA"
  else
    echo ""
    echo " [ATENÇÃO] O $IA_NOME NÃO está instalado. Se apareceu um erro acima, confira a internet e se algum antivírus bloqueou."
    echo " Depois, rode este instalador de novo e escolha o $IA_NOME. O resto da instalação continua normalmente."
    echo ""
  fi
fi

# ---------------------------------------------------------------- conferência final + modelos do Whisper
echo ""
echo " [3/3] Conferindo tudo e baixando os modelos de reconhecimento de fala..."
node motor/instalar.mjs ${IA:+--ia "$IA"} || erro

echo ""
echo " Pronto! Para abrir: \"VolktraEditor\" no menu de aplicativos (ou ./\"Abrir VolktraEditor.sh\" no terminal)."
echo " Para trocar de IA depois: no programa, menu lateral, \"Assistente de IA\""
echo " (a IA nova precisa estar instalada: rode este instalador de novo e escolha ela)."
pausar
exit 0
}
