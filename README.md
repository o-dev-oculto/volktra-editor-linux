# VolktraEditor para Linux (em preparação)

Esta pasta vai receber a versão Linux do VolktraEditor. Ela vai partir da **versão Mac** (`VolktraEditorMac`), porque o Mac já
trocou tudo o que era do Windows por código que funciona em sistemas parecidos com o Linux (bash, caminhos com `/`, sem PowerShell).

## O que já está pronto (no `motor/plataforma.mjs` da versão Mac)
- Pasta de dados: `~/.config/VolktraEditor` (ou `$XDG_CONFIG_HOME`).
- Abrir pasta/arquivo: `xdg-open`. Lixeira: `gio trash`.
- Janelas de escolher arquivo/pasta: `zenity`.
- Cofre de senhas: chave no chaveiro do sistema (`secret-tool`, pacote libsecret-tools) + AES-256-GCM.
- Placa de vídeo: NVENC (NVIDIA) → x264. Navegador: Chrome → Chromium do Playwright → Edge; ANGLE em OpenGL.
- Atalho: `VolktraEditor.desktop` no menu de aplicativos e na Área de Trabalho.
- yt-dlp: `yt-dlp_linux` / `yt-dlp_linux_aarch64` (sem Python).

## O que falta fazer
1. Copiar a versão Mac para cá quando ela estiver testada num Mac.
2. Trocar os `.command` por `.sh` (Instalar, Abrir, Atualizar, exemplos), com a instalação do Node pelo gerenciador de pacotes
   da distribuição (apt/dnf/pacman) ou pelo nodejs.org.
3. Fontes: Arial Black e Impact não vêm no Linux (pacote `ttf-mscorefonts-installer` no Ubuntu/Debian). Decidir: pedir o pacote ou
   trocar a fonte padrão da legenda por uma livre (ex.: Anton, Archivo Black).
4. Placa de vídeo AMD/Intel no Linux (VAAPI) — opcional; sem ela o vídeo sai pelo x264.
5. Testar em Ubuntu 24.04 e Fedora (GNOME e KDE).
6. Trocar o `REPO` do `motor/atualizar.mjs` pelo repositório do Linux, ajustar README/LEIA-ME/CLAUDE.md.
