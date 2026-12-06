# Host registry: the single place that says what each machine is.
#
#   system       nix platform
#   user         primary user name
#   context      "personal" | "work"            -> profiles/<context>/
#   formFactor   "desktop" | "laptop" | "headless" -> profiles/<formFactor>/
#   nixos        true  = full NixOS system (nixosConfigurations.<name>)
#                false = Home Manager only on another distro (homeConfigurations."<user>@<name>")
#   extraProfiles  optional list of further profiles/<name>/ to mix in
#
# Each host also has a directory hosts/<name>/ with home.nix
# (and default.nix + hardware.nix when nixos = true).
{
  tobi-ubuntu = {
    system = "x86_64-linux";
    user = "tobi";
    context = "personal";
    formFactor = "desktop";
    nixos = false;
  };

  tobi-ThinkPad-E15-Gen-3 = {
    system = "x86_64-linux";
    user = "tobi";
    context = "personal";
    formFactor = "laptop";
    nixos = false;
  };

  # Work laptop (Framework 13, AMD).
  tobi-procyde-fw13 = {
    system = "x86_64-linux";
    user = "tobi";
    context = "work";
    formFactor = "laptop";
    nixos = true;
  };

  # A throwaway NixOS machine to try things out:
  #   nix run .#nixosConfigurations.sandbox-vm.config.system.build.vm
  # Also serves as the template for your first real NixOS host.
  sandbox-vm = {
    system = "x86_64-linux";
    user = "tobi";
    context = "work";
    formFactor = "laptop";
    nixos = true;
  };
}
