# Instalação (Linux)

> Parte do CLAUDE.md do VolktraEditor (as regras gerais continuam lá). Ler antes de mexer nesta área.

## INSTALAÇÃO
- **`Instalar VolktraEditor.sh`** (bash): roda no terminal (`bash "Instalar VolktraEditor.sh"`); aberto sem terminal ("Executar como
  programa" no gerenciador de arquivos) ele se abre de novo num terminal (gnome-terminal, konsole, xfce4-terminal, mate-terminal,
  ptyxis, kgx, tilix, x-terminal-emulator, xterm). Passos:
  - **Node**: precisa do 20+ (22.13+ para a área YouTube). O Node das distribuições costuma ser antigo (Ubuntu 24.04 = 18), então o
    instalador oferece o **LTS oficial de nodejs.org** (`.tar.gz` de linux-x64/linux-arm64, conferido pelo `SHASUMS256.txt`) instalado
    **só para o usuário, sem senha**, em `~/.local/share/VolktraEditor/node`, com atalhos `node`/`npm`/`npx` em `~/.local/bin`.
  - **Programas do sistema** que faltarem: `zenity` (ou `kdialog`), `secret-tool`, `gio`, `xdg-open` — oferece instalar pelo
    gerenciador da distribuição (apt, dnf, pacman, zypper; nomes dos pacotes em `pacote()`), com `sudo`.
  - **Fontes da Microsoft**: no apt oferece `ttf-mscorefonts-installer` (o pacote mostra a licença da Microsoft para o usuário aceitar).
    Sem elas, o programa usa a Montserrat Black no lugar (ver "Fontes" abaixo).
  - `npm ci`, `chmod +x` nos `.sh` (pasta principal e `exemplos/*/`).
  - Sem Google Chrome/Edge: recomenda instalar o Chrome; no apt oferece `sudo npx playwright install-deps chromium`
    (bibliotecas que o Chromium do Playwright precisa).
  - Claude Code (instalador oficial: `curl -fsSL https://claude.ai/install.sh | bash`).
  - **`node motor/instalar.mjs`**: confere Node, distribuição/área de trabalho/sessão, programas do sistema, ffmpeg, codificador
    da placa (NVENC → x264), navegador (Chrome/Edge; sem eles, baixa o Chromium do Playwright), three.js, copia Arial Black e Impact
    das pastas de fontes do sistema (`/usr/share/fonts/truetype/msttcorefonts` etc.; na biblioteca ficam como `ariblk.ttf`/`impact.ttf`;
    são da Microsoft: não distribuir), baixa os modelos do Whisper em `modelos-voz/`, põe `~/.local/bin` no `~/.bashrc`/`~/.zshrc`
    e cria o atalho **VolktraEditor.desktop**. Grava `motor/instalacao.json`. `--sem-modelos` = só confere.
- **Dois cliques num `.sh`** no GNOME abre o editor de texto (padrão do Nautilus). Orientar: botão direito → "Executar como programa"
  ou rodar no terminal. Se o .zip foi extraído sem a permissão de executável: `chmod +x *.sh exemplos/*/*.sh`, ou `bash "<nome>.sh"`.
- **VolktraEditor.desktop** (`criarDesktopLinux` em `interface/janela.mjs`): criado em `~/.local/share/applications` (menu de
  aplicativos) e na Área de Trabalho (pasta do `xdg-user-dir DESKTOP`: "Área de Trabalho" em português), marcado como confiável
  (`gio set ... metadata::trusted true`). Roda `Abrir VolktraEditor.sh --sem-terminal` (avisos por zenity/kdialog/notify-send).
  `StartupWMClass=VolktraEditor` + `--class=VolktraEditor` na janela do Chrome: o painel mostra o ícone do VolktraEditor.
  Mudou a pasta de lugar → rodar o instalador de novo.
- **PATH**: programa aberto pelo menu não herda o PATH do `~/.bashrc`. Os `.sh` e o `motor/plataforma.mjs` somam `~/.local/bin`
  (node/npm/npx do instalador e o `claude`) e `~/.local/share/VolktraEditor/node/bin`.
- `package.json` tem `allowScripts` (npm 11+ bloqueia scripts de instalação): ffmpeg-static, onnxruntime-node, sharp,
  protobufjs precisam rodar. Se atualizar uma versão, atualizar ali também.
- `Abrir VolktraEditor.sh` avisa para rodar o instalador se faltar `node_modules`.
- Os `.sh` rodam tudo dentro de `{ … }` (o bash lê o bloco inteiro antes: a atualização pode trocar o próprio arquivo),
  começam com `[ -z "$BASH_VERSION" ] && exec bash "$0" "$@"` (quem rodar com `sh` cai no bash) e nenhum caminho de saída fecha
  sem mostrar a mensagem (`read -n 1` = "aperte qualquer tecla").
- **Todo `.sh` precisa de quebra de linha LF e permissão de executável** (`.gitattributes` força LF; no git, gravar com
  `git update-index --chmod=+x`). O atualizador devolve a permissão depois de aplicar um .zip (`corrigirPermissoes`).
- Textos da interface não falam em "navegador"/"aba"/"janela do servidor": o usuário vê uma janela de programa. Para "reiniciar",
  orientar: fechar a janela, esperar ~30 s (o servidor fecha uns 20 s depois) e abrir pelo VolktraEditor do menu de aplicativos.
- `licencas/` tem as licenças de terceiros (`TERCEIROS.txt` = bibliotecas; `fontes/` = licença de cada fonte).
- Conhecido: `transcrever.mjs --modelo Xenova/whisper-base` devolve 0 palavras (o `whisper-small`, padrão, funciona).

## Fontes (Arial Black / Impact no Linux)
- A Arial Black é a fonte padrão da legenda e dos carimbos, mas é da Microsoft e não vem no Linux. **`arquivoFonte(nome)`** do
  `motor/fontes.mjs` devolve o arquivo que existe de verdade: sem `ariblk.ttf`/`impact.ttf` na biblioteca, entrega a
  **Montserrat Black** (`montserrat-900.ttf`, `FONTE_LIVRE`, vem com o programa). Usam essa troca: `metricas`, `fonteParaLegenda`
  (legenda e carimbos do `editar.mjs`), as rotas `/fontes/` do servidor, do `animado.mjs` e do `tutorial.mjs`, a `/fonte.ttf`,
  o título padrão do animado e o `folha.mjs`.
- O tamanho continua igualado à Arial Black aprovada: sem o arquivo dela, `fonteParaLegenda` usa a escala medida (0,7091).
- Código novo que precise de uma fonte da biblioteca pelo nome: passar por `arquivoFonte()`, nunca montar o caminho de `ariblk.ttf` direto.
