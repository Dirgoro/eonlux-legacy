#!/usr/bin/env bash
# ==============================================================================
# EonLux Legacy - Script Orquestrador de Build (live-build)
# Executa a configuracao e compilacao da ISO a partir de config/eonlux-release.env
# ==============================================================================

set -euo pipefail

# 1. Localiza a raiz do repositorio independentemente de onde o script for chamado
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

ENV_FILE="config/eonlux-release.env"

# 2. Verifica e carrega as variaveis centrais da release
if [ ! -f "$ENV_FILE" ]; then
    echo "[ERRO] Arquivo de configuracao nao encontrado: $ENV_FILE" >&2
    exit 1
fi

set -a
# shellcheck source=config/eonlux-release.env
source "$ENV_FILE"
set +a

# 3. Valida variaveis obrigatorias antes de invocar o live-build
: "${DEBIAN_SUITE:?Variavel DEBIAN_SUITE nao definida em $ENV_FILE}"
: "${DEBIAN_ARCH:?Variavel DEBIAN_ARCH nao definida em $ENV_FILE}"
: "${DEBIAN_ARCHIVE_AREAS:?Variavel DEBIAN_ARCHIVE_AREAS nao definida em $ENV_FILE}"
: "${EONLUX_ISO_PREFIX:?Variavel EONLUX_ISO_PREFIX nao definida em $ENV_FILE}"
: "${EONLUX_VERSION:?Variavel EONLUX_VERSION nao definida em $ENV_FILE}"

echo "[INFO] Configurando live-build para Debian '${DEBIAN_SUITE}' (${DEBIAN_ARCH})..."

# 4. Executa o lb config usando os parametros centralizados
lb config \
    --architectures "${DEBIAN_ARCH}" \
    --distribution "${DEBIAN_SUITE}" \
    --parent-distribution "${DEBIAN_SUITE}" \
    --archive-areas "${DEBIAN_ARCHIVE_AREAS}" \
    --parent-archive-areas "${DEBIAN_ARCHIVE_AREAS}" \
    --mirror-bootstrap "${DEBIAN_MIRROR_BOOTSTRAP}" \
    --mirror-chroot "${DEBIAN_MIRROR_CHROOT}" \
    --mirror-chroot-security "${DEBIAN_MIRROR_CHROOT_SECURITY}" \
    --mirror-binary "${DEBIAN_MIRROR_BINARY}" \
    --debian-installer none \
    --iso-application "${EONLUX_DIST_NAME}" \
    --iso-publisher "${EONLUX_DIST_NAME}" \
    --iso-volume "EONLUX_${DEBIAN_SUITE^^}"

echo "[INFO] Iniciando lb build..."

# 5. Compila a imagem do sistema e gera a ISO
lb build

# 6. Localiza a ISO gerada, padroniza o nome final e cria o checksum SHA-256
GENERATED_ISO="$(ls -1 live-image-"${DEBIAN_ARCH}".hybrid.iso 2>/dev/null || true)"
FINAL_ISO="${EONLUX_ISO_PREFIX}-${DEBIAN_SUITE}-${EONLUX_VERSION}-${DEBIAN_ARCH}.iso"

if [ -n "$GENERATED_ISO" ] && [ -f "$GENERATED_ISO" ]; then
    mv -f "$GENERATED_ISO" "$FINAL_ISO"
    sha256sum "$FINAL_ISO" > "${FINAL_ISO}.sha256"
    echo "[SUCESSO] Imagem gerada: $FINAL_ISO"
    echo "[SUCESSO] Checksum gerado: ${FINAL_ISO}.sha256"
else
    echo "[ERRO] Nenhuma imagem ISO esperada foi encontrada apos o lb build." >&2
    exit 1
fi
