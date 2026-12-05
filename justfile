# List recipes
default:
    @just --list

# Apply this machine's config (NixOS or Home Manager, detected automatically)
switch:
    if [ -e /etc/NIXOS ]; then nh os switch .; else nh home switch . -- -b hm-backup; fi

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

# Install the Ubuntu system packages listed in ubuntu/apt-packages.txt (missing ones only)
apt:
    #!/usr/bin/env bash
    set -euo pipefail
    mapfile -t want < <(sed 's/#.*//' ubuntu/apt-packages.txt | awk 'NF { print $1 }')
    missing=()
    for p in "${want[@]}"; do
      dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q "install ok installed" || missing+=("$p")
    done
    if (( ${#missing[@]} )); then
      sudo apt-get update && sudo apt-get install -y --no-install-recommends "${missing[@]}"
    else
      echo "All ${#want[@]} apt packages are installed."
    fi

# Edit a secrets file, e.g. `just secrets personal`
secrets name:
    sops secrets/{{name}}.yaml

# Boot the sandbox NixOS VM
vm:
    nix run .#nixosConfigurations.sandbox-vm.config.system.build.vm
