
#!/usr/bin/env bash

set -euo pipefail

# ============================================================
# OCPiT - Overwatch Competitive Pi Tracker
# Server Setup Script
#
# Target:
#   Orange Pi Zero 3
#   Ubuntu 22.04 LTS (Jammy Jellyfish)
#   ARM64 / aarch64
#
# Installs:
#   - Essential system utilities
#   - Docker Engine
#   - Docker Compose
#   - Docker Buildx
#   - SQLite CLI
#   - Tailscale
# ============================================================

echo ""
echo "============================================================"
echo " OCPiT - Server Installation"
echo "============================================================"
echo ""

# ------------------------------------------------------------
# 1. Check privileges and identify the original user
# ------------------------------------------------------------

if [[ $EUID -eq 0 ]]; then
    SUDO=""
    INSTALL_USER="${SUDO_USER:-root}"
else
    SUDO="sudo"
    INSTALL_USER="$USER"
fi

echo "[INFO] Installation user: $INSTALL_USER"

# ------------------------------------------------------------
# 2. Check operating system
# ------------------------------------------------------------

if [[ ! -f /etc/os-release ]]; then
    echo "[ERROR] Cannot identify operating system."
    exit 1
fi

source /etc/os-release

if [[ "$ID" != "ubuntu" || "$VERSION_ID" != "22.04" ]]; then
    echo "[ERROR] This script is intended for Ubuntu 22.04 LTS."
    echo "[INFO] Detected: $PRETTY_NAME"
    exit 1
fi

ARCH=$(dpkg --print-architecture)

if [[ "$ARCH" != "arm64" ]]; then
    echo "[ERROR] Expected ARM64 architecture."
    echo "[INFO] Detected: $ARCH"
    exit 1
fi

echo "[INFO] Operating system: $PRETTY_NAME"
echo "[INFO] Architecture: $ARCH"

# ------------------------------------------------------------
# 3. Update system packages
# ------------------------------------------------------------

echo ""
echo "[STEP 1/6] Updating system packages..."

$SUDO apt update
$SUDO apt upgrade -y

# ------------------------------------------------------------
# 4. Install essential utilities
# ------------------------------------------------------------

echo ""
echo "[STEP 2/6] Installing essential utilities..."

$SUDO apt install -y \
    git \
    curl \
    wget \
    ca-certificates \
    gnupg \
    lsb-release \
    software-properties-common \
    build-essential \
    python3 \
    python3-pip \
    sqlite3 \
    jq \
    unzip \
    zip \
    rsync \
    htop \
    tree \
    nano \
    vim \
    tmux \
    ncdu

# ------------------------------------------------------------
# 5. Install Docker Engine, Compose and Buildx
# ------------------------------------------------------------

echo ""
echo "[STEP 3/6] Installing Docker..."

$SUDO install -m 0755 -d /etc/apt/keyrings

$SUDO curl -fsSL \
    https://download.docker.com/linux/ubuntu/gpg \
    -o /etc/apt/keyrings/docker.asc

$SUDO chmod a+r /etc/apt/keyrings/docker.asc

DOCKER_CODENAME="${UBUNTU_CODENAME:-$VERSION_CODENAME}"

echo \
    "deb [arch=$ARCH signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $DOCKER_CODENAME stable" \
    | $SUDO tee /etc/apt/sources.list.d/docker.list > /dev/null

$SUDO apt update

$SUDO apt install -y \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin

# Enable and start Docker
$SUDO systemctl enable docker
$SUDO systemctl start docker

# Add installation user to Docker group
if [[ "$INSTALL_USER" != "root" ]]; then
    $SUDO usermod -aG docker "$INSTALL_USER"
    echo "[INFO] Added $INSTALL_USER to the Docker group."
fi

# ------------------------------------------------------------
# 6. Install Tailscale
# ------------------------------------------------------------

echo ""
echo "[STEP 4/6] Installing Tailscale..."

curl -fsSL https://tailscale.com/install.sh | $SUDO sh

$SUDO systemctl enable --now tailscaled

# ------------------------------------------------------------
# 7. Verify installations
# ------------------------------------------------------------

echo ""
echo "[STEP 5/6] Verifying installations..."

echo ""
echo "=== SYSTEM ==="
lsb_release -a
uname -m

echo ""
echo "=== DOCKER ==="
$SUDO docker --version
$SUDO docker compose version
$SUDO docker buildx version

echo ""
echo "=== SERVICES ==="
$SUDO systemctl is-active docker
$SUDO systemctl is-active tailscaled

echo ""
echo "=== SQLITE ==="
sqlite3 --version

echo ""
echo "=== GIT ==="
git --version

# ------------------------------------------------------------
# 8. Display system resources
# ------------------------------------------------------------

echo ""
echo "[STEP 6/6] Checking system resources..."

echo ""
echo "=== MEMORY ==="
free -h

echo ""
echo "=== STORAGE ==="
df -h

echo ""
echo "=== BLOCK DEVICES ==="
lsblk

# ------------------------------------------------------------
# Installation completed
# ------------------------------------------------------------

echo ""
echo "============================================================"
echo " OCPiT SERVER INSTALLATION COMPLETED"
echo "============================================================"
echo ""
echo "Next steps:"
echo ""
echo "1. Log out and reconnect to apply Docker group permissions."
echo ""
echo "2. Verify Docker:"
echo "   docker ps"
echo ""
echo "3. Authenticate Tailscale:"
echo "   sudo tailscale up"
echo ""
echo "4. Check Tailscale connection:"
echo "   tailscale status"
echo ""
echo "5. Check your Tailscale IP:"
echo "   tailscale ip -4"
echo ""
echo "Your Orange Pi is ready for the OCPiT deployment setup!"
echo ""
