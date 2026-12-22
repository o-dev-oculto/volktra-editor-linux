# Versão Linux — o que muda e como testar

> Parte do CLAUDE.md do VolktraEditor (versão Linux). Ler antes de mexer em qualquer coisa que fale com o sistema
> (gerenciador de arquivos, Lixeira, chaveiro, janelas de escolher arquivo, placa de vídeo, navegador, fontes, atalhos, terminal).
> A versão Linux veio da versão Mac (`VolktraEditorMac`), que já tinha trocado o que era do Windows por bash e caminhos com `/`.

## Onde fica o que muda de um sistema para outro
Tudo em **`motor/plataforma.mjs`**. O resto do programa só chama as funções de lá:

| Coisa | Linux | Função |
|---|---|---|
| Atalhos | `.sh` (bash, LF, executável) | `atalho('Abrir')`, `EXT_ATALHO` |
| Dados fora da pasta do programa | `~/.config/VolktraEditor` (ou `$XDG_CONFIG_HOME`) | `PASTA_APP` |
| Node.js do instalador | `~/.local/share/VolktraEditor/node` (+ atalhos em `~/.local/bin`) | `PASTA_NODE_LINUX` |
| npm / npx | `npm` / `npx` | `NPM`, `NPX` |
| Notificação "vídeo pronto" | `notify-send` (sem ele, só não avisa) | `notificar()` |
| Placa de vídeo | NVENC (NVIDIA) → x264 | `codecsVideo(listaDoWindows)` |
| Navegador que desenha os quadros | Chrome → Chromium do Playwright → Edge; ANGLE em OpenGL | `CANAIS_NAVEGADOR`, `ARGS_GPU_NAVEGADOR` |
| Janela do programa (modo --app) | google-chrome, chromium, microsoft-edge, brave (pelo `which`); `--class=VolktraEditor` | `acharNavegador()` |
| Abrir pasta / endereço | `xdg-open` | `abrirPasta`, `abrirEndereco` |
| Mostrar arquivo na pasta | D-Bus `org.freedesktop.FileManager1.ShowItems` (Nautilus, Dolphin, Nemo...) → `xdg-open` da pasta | `mostrarArquivo` |
| Lixeira | `gio trash` | `paraLixeira` |
| Escolher arquivo / pasta | `zenity` (GNOME, Xfce...) ou `kdialog` (KDE) | `janelaArquivos`, `janelaPasta` (+ versões Sync) |
| Cofre (tokens YouTube, chaves do banco de mídia) | chave aleatória no chaveiro do sistema (`secret-tool`, pela entrada padrão) + AES-256-GCM | `cofreCifrar`, `cofreDecifrar` |
| Fontes da Microsoft | `/usr/share/fonts/truetype/msttcorefonts` e outras (`Arial_Black.ttf`); sem elas, Montserrat Black | `acharFonteSistema`, `arquivoFonte` (`motor/fontes.mjs`) |
| Área de Trabalho | `xdg-user-dir DESKTOP` (nome muda com o idioma) | `pastaAreaDeTrabalho` |
| Terminal com o andamento da atualização | gnome-terminal, konsole, xfce4-terminal, mate-terminal, ptyxis, kgx, tilix, x-terminal-emulator, xterm | `abrirTerminalComLog` |
| Encerrar processo e filhos | `process.kill(-pid)` (processos abertos com `detached`) | `matarArvore` |
| Claude Code | `~/.local/bin/claude` (somado ao PATH; o instalador põe no `~/.bashrc`/`~/.zshrc`) | `PASTA_CLAUDE` |
| yt-dlp | `yt-dlp_linux` / `yt-dlp_linux_aarch64` (não precisa de Python) | `motor/ytdlp.mjs` |
| Atalho no menu e na Área de Trabalho | `VolktraEditor.desktop` | `criarAtalho` (`interface/janela.mjs`) |

O mesmo `plataforma.mjs` mantém os caminhos do **Mac** e do **Windows** iguais aos originais: dá para juntar as três versões num
código só no futuro.

## Ainda não testado num Linux de verdade (escrito no Windows)
Rodar este roteiro no **Ubuntu 24.04** e no **Fedora** (de preferência um com GNOME e outro com KDE; um com placa NVIDIA) e anotar o que falhar:
1. Baixar o .zip do GitHub, extrair, rodar `bash "Instalar VolktraEditor.sh"` no terminal. Testar também botão direito →
   "Executar como programa" (tem que abrir um terminal sozinho).
   - sem Node / com o Node 18 do apt: baixa o LTS oficial para `~/.local/share/VolktraEditor/node`, `node -v` funciona num terminal novo.
   - programas do sistema: oferece `sudo apt/dnf install` dos que faltarem (no Fedora: zenity e libsecret costumam faltar no KDE).
   - Ubuntu: oferece `ttf-mscorefonts-installer` (precisa do repositório multiverse; a licença aparece no terminal).
   - `npm ci` termina (sharp, onnxruntime-node e ffmpeg-static baixam a versão do Linux).
   - `node motor/instalar.mjs`: placa (NVENC numa NVIDIA, senão x264); navegador; fontes (copiadas, ou o aviso da Montserrat Black);
     Whisper baixado; `~/.bashrc` com o `~/.local/bin`; **VolktraEditor** no menu de aplicativos e na Área de Trabalho, com o ícone verde.
2. Abrir pelo menu de aplicativos: janela de programa (Chrome --app), sem terminal, com o ícone do VolktraEditor no painel/dock.
   Fechar a janela fecha o servidor (~90 s). Testar em Wayland e em X11.
3. Gerar o exemplo: `./exemplos/animado/"Gerar exemplo animado.sh"` → vídeo sai e abre no player. Conferir com
   `node motor/conferir.mjs --de exemplos/animado/video_editado.mp4` (H.264 1080×1920 30 fps, -14 LUFS).
4. Editar um vídeo com narração (Whisper + editar.mjs) e um vídeo tutorial (tutorial.mjs) pela tela, com o "Editar agora".
   Sem as fontes da Microsoft: legenda e carimbos em Montserrat Black, do mesmo tamanho visual.
5. Meus vídeos: 📁 abre no gerenciador de arquivos; excluir vai para a Lixeira; "Limpar arquivos temporários".
6. Área YouTube: cadastrar credenciais (secret-tool no GNOME Keyring / KWallet), escolher vídeos pela janela do zenity/kdialog,
   "mostrar no gerenciador de arquivos" (arquivo selecionado).
7. Banco de mídia (chave Pexels no chaveiro), Cortes de live (yt-dlp_linux baixa sozinho), Gravar narração (permissão de microfone
   no Chrome; PipeWire/PulseAudio).
8. Atualizações: "Atualizar agora" (as etapas aparecem na mesma janela), "Voltar para a versão anterior", o botão "Consertar" e o `Atualizar VolktraEditor.sh`.
9. Assistentes de IA: instalar (vai para `~/.local/bin`), entrar na conta de cada uma (a página abre sozinha), Testar, Cancelar no meio (não pode
   sobrar processo) e a chave do Gemini (secret-tool). Boas-vindas numa pasta nova, com o download dos modelos de fala.

## Conhecido / a fazer
- **Repositório de atualização**: `REPO` no `motor/atualizar.mjs` = `o-dev-oculto/volktra-editor-linux` (o repositório desta versão; o README,
  o LEIA-ME e o instalador do Kit Premium citam o mesmo endereço). Mudou o repositório → trocar nos quatro.
- **Placa AMD/Intel (VAAPI)**: ainda não. Sem NVIDIA, o vídeo sai pelo x264 (funciona, mais lento). Para usar: `h264_vaapi` com
  `-vaapi_device /dev/dri/renderD128` e `format=nv12,hwupload` no fim do filtro de cada script — mexe nos filtros, testar com calma.
  Conferir também se o ffmpeg do `ffmpeg-static` do Linux tem o NVENC (se não tiver, o instalador avisa "x264").
- **Chromium das distribuições** (snap do Ubuntu, `chromium` do Fedora/Arch) não é usado para desenhar os quadros (o Playwright só
  conhece os canais chrome/msedge e o Chromium dele). A janela do programa usa, se for o único navegador.
- **Instalador do Kit Premium para Linux** (`Instalar Kit Premium.sh`, na raiz do `VolktraEditor-Kit-Premium-<versão>-Linux.zip`):
  mesmo papel do `.bat` + `instalar-kit.ps1` do Windows (acha o VolktraEditor, baixa do GitHub `o-dev-oculto/volktra-editor-linux` se faltar,
  roda o `Instalar VolktraEditor.sh` se ele não terminou, depois `node premium/instalar-kit.mjs --pasta X`). Escrito e testado no
  Git Bash do Windows; **ainda não rodou num Linux de verdade** — testar: kit extraído dentro e fora da pasta do programa, sem o
  programa (baixa e instala), a janela de escolher pasta (zenity/kdialog), o "Executar como programa".
- Textos que o programa manda para o Claude (prompts em `interface/*.mjs`) ainda escrevem caminhos com `\`: o CLAUDE.md avisa o Claude
  para trocar por `/`. Limpar aos poucos.
- Prévias da tela que desenham com `"Arial Black"` pelo nome no CSS/canvas (ex.: miniaturas de estilos) caem na fonte padrão do
  navegador quando ela não está instalada: só aparência, o vídeo usa a fonte certa.
