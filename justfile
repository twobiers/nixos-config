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

# Edit a secrets file, e.g. `just secrets personal`
secrets name:
    sops secrets/{{name}}.yaml

# Boot the sandbox NixOS VM
vm:
    nix run .#nixosConfigurations.sandbox-vm.config.system.build.vm
