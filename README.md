# EonLux Legacy

**EonLux Legacy** é uma distribuição Linux *live* personalizada baseada no **Debian 13 (Trixie) `amd64`** com ambiente **XFCE**, pensada para máquinas com hardware legado (**1 GB a 2 GB de RAM**) e compilação automatizada via `live-build` e GitHub Actions.

## Visão Geral e Objetivos

* **Base do sistema:** Debian 13 (`trixie`) `amd64` em imagem híbrida (`iso-hybrid`) com suporte a arranque em **BIOS (`grub-pc`)** e **UEFI (`grub-efi`)**
* **Foco em leveza:** Ambiente **XFCE** enxuto com gerenciador de arquivos **Thunar**, suporte a **Flatpak**, otimizações de memória (`zram`/swap), exclusão de cliente de e-mail e sem `cups` na imagem *live*
* **Identidade visual:** Paleta em azul-marinho escuro, ciano e branco, com tema gráfico dedicado no **GRUB2** (`eonlux-legacy`), logótipo oficial centralizado e botões de janela ordenados da esquerda para a direita como **Minimizar, Maximizar e Fechar**
* **Automação de build:** Compilação em contêiner `debian:trixie` (`--privileged`) por meio de `build.sh`, hooks `live-build` e workflows do GitHub Actions com geração de checksum `.sha256`

## Estrutura Principal do Repositório

```text
.
├── build.sh                                                   # Script principal de configuração e build da ISO (live-build)
├── .github/workflows/                                         # Workflows de validação e compilação da ISO
├── config/
│   ├── archives/                                              # Repositórios adicionais (security / updates)
│   ├── bootloaders/
│   │   └── grub-pc/
│   │       ├── grub.cfg                                       # Entradas do menu GRUB2 (fonte única)
│   │       └── themes/
│   │           └── eonlux-legacy/
│   │               ├── theme.txt                              # Layout e posições do tema GRUB2
│   │               └── background.png                         # Fundo gráfico do bootloader (1024x768)
│   ├── hooks/
│   │   ├── live/
│   │   │   └── 050-eonlux-grub-theme.hook.binary              # Gera/aplica assets do GRUB2 e resolve paths de kernel/initrd
│   │   └── normal/
│   │       └── 030-eonlux-configure-autologin.hook.chroot   # Configura usuário padrão, senha, grupos e PAM do LightDM
│   ├── includes.chroot/
│   │   ├── etc/
│   │   │   ├── live/config.conf.d/eonlux-user.conf            # Parâmetros do live-config para o usuário live
│   │   │   ├── lightdm/lightdm.conf.d/                        # Configurações de sessão e autologin do LightDM
│   │   │   └── modprobe.d/blacklist-piix4.conf                # Oculta avisos do controlador SMBus (i2c_piix4) em VMs
│   │   └── usr/share/eonlux-legacy/                           # Logótipo oficial, wallpapers e assets do sistema
│   └── package-lists/
│       └── eonlux-base.list.chroot                            # Lista enxuta de pacotes base, XFCE e utilitários
