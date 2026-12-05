# Profiles

A profile is a bundle of settings for one aspect of a machine. Each host in
`hosts/default.nix` gets these automatically:

- `common`: personal data that applies on every machine

- context: `personal` or `work` (identity, accounts, secrets, work/private tools)
- form factor: `desktop`, `laptop` or `headless` (GUI, power, hardware)

plus anything in its `extraProfiles` list.

Each profile directory may contain `home.nix` (Home Manager) and/or
`nixos.nix` (NixOS, only used on NixOS hosts). Missing files are skipped.

Profiles set values with `lib.mkDefault` so a host can still override them.
