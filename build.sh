#!/usr/bin/env bash
# ==============================================================================
# EonLux Legacy - Script Principal de Compilacao da ISO (live-build)
# Base: Debian 13 (Trixie) amd64 + XFCE | Foco: Hardware Legado (1 GB - 2 GB RAM)
# Suporte hibrido: BIOS (grub-pc) + UEFI (grub-efi)
# ==============================================================================

set -euo pipefail

DISTRO_NAME="eonlux-legacy"
DISTRO_VERSION="1.0"
DEBIAN_SUITE="trixie"
ARCH="amd64"
FINAL_ISO="${DISTRO_NAME}-${DISTRO_VERSION}-${ARCH}.iso"
FINAL_SHA256="${FINAL_ISO}.sha256"

export LB_CONTENTS="false"

cleanup_on_error() {
    local exit_code=$?
    if [ "$exit_code" -ne 0 ]; then
        echo "[ERRO] build.sh interrompido com codigo ${exit_code}. Limpando montagens residuais..."
        for mnt in chroot/dev/pts chroot/dev chroot/proc chroot/sys chroot/run; do
            if mountpoint -q "$mnt" 2>/dev/null; then
                umount -lf "$mnt" 2>/dev/null || true
            fi
        done
    fi
}
trap cleanup_on_error EXIT

echo "[INFO] Configurando ambiente live-build para ${DISTRO_NAME} ${DISTRO_VERSION} (${DEBIAN_SUITE}/${ARCH})..."

# 1. Garante permissao de execucao em todos os hooks antes do lb config/build
if [ -d "config/hooks" ]; then
    find config/hooks -type f \( -name "*.hook.chroot" -o -name "*.hook.binary" \) -exec chmod +x {} +
fi

# 2. Garante que arquivos de configuracao do GRUB2 usem quiet loglevel=3 se existirem
if [ -d "config/bootloaders" ]; then
    find config/bootloaders -type f \( -name "*.cfg" -o -name "*.conf" \) -exec sed -i -E 's/\b(quiet|splash|loglevel=[0-9]+)\b//g; s/  +/ /g' {} +
    find config/bootloaders -type f -name "*.cfg" -exec sed -i -E 's/(linux(\.c32|efi)?[[:space:]]+[^[:space:]]+[^#]*)/\1 quiet loglevel=3/g' {} +
fi

# 3. Configura os repositorios oficiais trixie-security e trixie-updates
mkdir -p config/archives
cat <<EOF > config/archives/eonlux-security.list.chroot
deb http://security.debian.org/debian-security ${DEBIAN_SUITE}-security main contrib non-free non-free-firmware
deb http://deb.debian.org/debian ${DEBIAN_SUITE}-updates main contrib non-free non-free-firmware
EOF
cp -f config/archives/eonlux-security.list.chroot config/archives/eonlux-security.list.binary

# 4. Configura o live-build para Debian Trixie amd64 com boot hibrido e console silencioso
lb config \
    --mode debian \
    --distribution "${DEBIAN_SUITE}" \
    --architectures "${ARCH}" \
    --linux-flavours "${ARCH}" \
    --linux-packages "linux-image" \
    --archive-areas "main contrib non-free non-free-firmware" \
    --mirror-bootstrap "http://deb.debian.org/debian" \
    --mirror-chroot "http://deb.debian.org/debian" \
    --mirror-chroot-security "http://security.debian.org/debian-security" \
    --mirror-binary "http://deb.debian.org/debian" \
    --mirror-binary-security "http://security.debian.org/debian-security" \
    --security false \
    --binary-images iso-hybrid \
    --bootloaders "grub-pc,grub-efi" \
    --bootappend-live "boot=live components quiet loglevel=3 systemd.show_status=false" \
    --debian-installer none \
    --apt-recommends false \
    --apt-indices false \
    --memtest none \
    --iso-application "EonLux Legacy" \
    --iso-publisher "EonLux Project" \
    --iso-volume "EONLUX_LEGACY"

# Desativa explicitamente o download/geracao de Contents no config/binary se presente
if [ -f "config/binary" ]; then
    if grep -q '^LB_CONTENTS=' config/binary; then
        sed -i 's/^LB_CONTENTS=.*/LB_CONTENTS="false"/' config/binary
    else
        echo 'LB_CONTENTS="false"' >> config/binary
    fi
fi

# 5. Inicia a construcao da imagem ISO
echo "[INFO] Iniciando compilacao da ISO..."
lb build

# 6. Padroniza o nome da ISO final, valida checksum SHA-256 e exibe resumo
GENERATED_ISO=$(find . -maxdepth 1 -type f -name "live-image-${ARCH}*.iso" | head -n 1 || true)

if [ -n "$GENERATED_ISO" ] && [ "$GENERATED_ISO" != "./${FINAL_ISO}" ]; then
    mv -f "$GENERATED_ISO" "$FINAL_ISO"
fi

if [ -f "$FINAL_ISO" ]; then
    sha256sum "$FINAL_ISO" > "$FINAL_SHA256"
    sha256sum -c "$FINAL_SHA256"
    echo "[OK] ISO gerada com sucesso: ${FINAL_ISO}"
    echo "[OK] Checksum SHA-256 verificado: ${FINAL_SHA256}"
    ls -lh "$FINAL_ISO" "$FINAL_SHA256"
else
    echo "[ERRO] Falha ao localizar a imagem ISO final."
    exit 1
fi
