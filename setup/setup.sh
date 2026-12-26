#!/usr/bin/env bash
set -euo pipefail

PROFILE="${1:-}"
if [[ "$PROFILE" != "laptop" && "$PROFILE" != "desktop" ]]; then
    echo "Usage: $0 <laptop|desktop>"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIRS=("$SCRIPT_DIR/common" "$SCRIPT_DIR/$PROFILE")

read_list() {
    local file="$1"
    [[ -f "$file" ]] || return 0
    grep -vE '^\s*(#|$)' "$file" || true
}

echo "==> Applying profile: common + $PROFILE"

#enable rpmfusion
FEDORA_VER="$(rpm -E %fedora)"
rpmfusion_pkgs=()

if ! rpm -q rpmfusion-free-release >/dev/null 2>&1; then
    rpmfusion_pkgs+=("https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VER}.noarch.rpm")
fi
if ! rpm -q rpmfusion-nonfree-release >/dev/null 2>&1; then
    rpmfusion_pkgs+=("https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VER}.noarch.rpm")
fi

if (( ${#rpmfusion_pkgs[@]} )); then
    echo "Enabling RPM Fusion repositories..."
    sudo dnf install -y "${rpmfusion_pkgs[@]}"
fi

#enable coprs
for dir in "${DIRS[@]}"; do
    while read -r copr; do
        repo_name="${copr#*/}"
        if ! dnf repolist --enabled | grep -qi "$repo_name"; then
            echo "Enabling COPR: $copr"
            sudo dnf copr enable -y "$copr"
        fi
    done < <(read_list "$dir/coprs.txt")
done

#install dnf packages
pkgs=()
for dir in "${DIRS[@]}"; do
    while read -r pkg; do
        pkgs+=("$pkg")
    done < <(read_list "$dir/packages.txt")
done
if (( ${#pkgs[@]} )); then
    echo "Installing DNF packages..."
    sudo dnf install -y "${pkgs[@]}"
fi

#install flatpaks
flatpaks=()
for dir in "${DIRS[@]}"; do
    while read -r app; do
        flatpaks+=("$app")
    done < <(read_list "$dir/flatpaks.txt")
done
if (( ${#flatpaks[@]} )); then
    if ! flatpak remotes | grep -q '^flathub'; then
        flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    fi
    echo "Installing Flatpaks..."
    flatpak install -y --noninteractive flathub "${flatpaks[@]}"
fi

#system services
for dir in "${DIRS[@]}"; do
    while read -r unit; do
        echo "Enabling system unit: $unit"
        sudo systemctl enable --now "$unit"
    done < <(read_list "$dir/system-services.txt")
done

#user services
for dir in "${DIRS[@]}"; do
    while read -r unit; do
        echo "Enabling user unit: $unit"
        systemctl --user enable --now "$unit"
    done < <(read_list "$dir/user-services.txt")
done

if systemctl --user list-unit-files | grep -q '^dms\.service'; then
    systemctl --user add-wants niri.service dms
fi

#ensure the nvidia driver isn't removed
# not sure if this is needed
# if rpm -q akmod-nvidia-580xx >/dev/null 2>&1; then
#     sudo dnf mark user akmod-nvidia-580xx
# fi

echo "==> Done."
