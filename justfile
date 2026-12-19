# List recipes
default:
    @just --list

# Apply this machine's config (NixOS or Home Manager, detected automatically)
switch:
    if [ -e /etc/NIXOS ]; then nh os switch .; else nh home switch . -b hm-backup; fi

# Show what would change without applying
diff:
    if [ -e /etc/NIXOS ]; then nh os build . ; else nh home build . ; fi

# Evaluate and build every host for this system
check:
    nix flake check

fmt:
    nix fmt

update:
    nix flake update

# Install the Ubuntu system packages (and PPAs) listed in ubuntu/apt-packages.txt (missing ones only)
apt:
    #!/usr/bin/env bash
    set -euo pipefail
    mapfile -t entries < <(sed 's/#.*//' ubuntu/apt-packages.txt | awk 'NF { print $1 }')
    want=()
    added=0
    for e in "${entries[@]}"; do
      if [[ $e == ppa:* ]]; then
        # Launchpad PPA ppa:<user>/<name> -> a sources file named <user>-ubuntu-<name>-*
        p=${e#ppa:}
        if ! ls /etc/apt/sources.list.d/"${p%%/*}-ubuntu-${p#*/}"-* >/dev/null 2>&1; then
          sudo add-apt-repository -y -n "$e"
          added=1
        fi
      else
        want+=("$e")
      fi
    done
    (( added )) && sudo apt-get update
    missing=()
    for p in "${want[@]}"; do
      dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q "install ok installed" || missing+=("$p")
    done
    if (( ${#missing[@]} )); then
      sudo apt-get update && sudo apt-get install -y --no-install-recommends "${missing[@]}"
    else
      echo "All ${#want[@]} apt packages are installed."
    fi

# Ubuntu: install or update Discord from the official .deb (NixOS: apps.nix).
# Not from Nix there: AppArmor blocks its bubblewrap sandbox.
discord:
    #!/usr/bin/env bash
    set -euo pipefail
    dir=$(mktemp -d)
    trap 'rm -rf "$dir"' EXIT
    curl -fL -o "$dir/discord.deb" 'https://discord.com/api/download?platform=linux&format=deb'
    chmod 755 "$dir"
    sudo apt-get install -y "$dir/discord.deb"

# Install the Ubuntu udev rules in ubuntu/udev and apply them to connected devices
udev:
    sudo install -m 644 -t /etc/udev/rules.d ubuntu/udev/*.rules
    sudo udevadm control --reload
    sudo udevadm trigger --action=add --subsystem-match=usb

# Ubuntu, home machines only: resolve the homelab domains via Blocky, even with Proton VPN on
resolved:
    sudo install -D -m 644 ubuntu/resolved/homelab.conf /etc/systemd/resolved.conf.d/homelab.conf
    sudo systemctl restart systemd-resolved

# Edit a secrets file, e.g. `just secrets personal`
secrets name:
    sops secrets/{{name}}.yaml

# Boot the sandbox NixOS VM
vm:
    nix run .#nixosConfigurations.sandbox-vm.config.system.build.vm
