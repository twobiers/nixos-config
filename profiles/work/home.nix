{
  config,
  lib,
  pkgs,
  ...
}:
{
  my.git = {
    name = lib.mkDefault "twobiers"; # TODO: work identity
    email = lib.mkDefault "22715034+twobiers@users.noreply.github.com"; # TODO: work email
    signingKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKVhftsDYiSsqZG/bFl/a8rDWTTUYdFpiSJFdBxzMtTL";
  };

  # SSH keys (and git signing) come from 1Password's agent.
  home.sessionVariables.SSH_AUTH_SOCK = lib.mkDefault "$HOME/.1password/agent.sock";

  my.kubernetes.enable = lib.mkDefault true;

  # DMS's built-in Amber theme (Blue on personal machines). Set again on every
  # switch, so a theme picked in the UI only lasts until then.
  my.desktop.dms.settings.currentThemeName = lib.mkDefault "amber";

  # The office widescreen (more setups: profiles/common/home.nix). Not a
  # setups entry: side-by-side setups align bottom edges, which would raise
  # the screen 320 logical px from the desk's layout (niri's default, top
  # edges aligned). No position, so niri keeps placing it like that.
  my.desktop.niri.outputs."LG Electronics LG ULTRAWIDE 404NTBK65021" = {
    mode = "3840x1600";
    scale = 1;
  };

  # Company clusters: one encrypted bundle (all OIDC contexts), split into
  # ~/.kube/<context>.yaml per cluster at runtime, so no cluster names end up
  # in this repo.
  sops.secrets."kube/procyde" = { };
  my.kubernetes.kubeconfigBundles = [ config.sops.secrets."kube/procyde".path ];

  # Company wallpaper, an encrypted binary.
  sops.secrets.wallpaper = {
    sopsFile = ../../secrets/work/wallpaper;
    format = "binary";
    path = "${config.xdg.dataHome}/backgrounds/work.png";
  };
  dconf.settings."org/gnome/desktop/background" = lib.mkIf config.my.desktop.gnome.enable (
    let
      uri = "file://${config.sops.secrets.wallpaper.path}";
    in
    {
      picture-uri = uri;
      picture-uri-dark = uri;
    }
  );

  # WorkAdventure as a Brave app window. URL and window class are secret.
  sops.secrets."workadventure/url" = { };
  sops.secrets."workadventure/wm-class" = { };
  sops.templates."workadventure.desktop" = {
    path = "${config.xdg.dataHome}/applications/workadventure.desktop";
    content = ''
      [Desktop Entry]
      Type=Application
      Name=WorkAdventure
      Comment=Virtual office
      Exec=brave --app=${config.sops.placeholder."workadventure/url"}
      Icon=${./workadventure.png}
      Categories=Network;WebBrowser;
      StartupWMClass=${config.sops.placeholder."workadventure/wm-class"}
      Terminal=false
    '';
  };

  my.desktop = {
    brave = {
      enable = lib.mkDefault true;
      extensions = [ "aeblfdkhhhdcdjpifhhbdiojplfjncoa" ]; # 1Password
    };
    autostart._1password = "1password --silent";
  };

  my.vscode.extraExtensions = [
    "editorconfig.editorconfig"
    "esbenp.prettier-vscode"
    "github.github-vscode-theme"
    "github.vscode-github-actions"
    "hashicorp.hcl"
    "mikestead.dotenv"
    "ms-python.vscode-pylance"
    "tim-koehler.helm-intellisense"
    "vue.volar"
  ];

  my.packages.extra = with pkgs; [
    chezmoi # until the work machine's dotfiles have moved here
    difftastic
    glab
    mcp-nixos
  ];

  # Password logins for some work hosts: ssh/scp wrappers (zsh) hand the
  # prompt to ~/.ssh/askpass, which answers only for user@host pairs in
  # ~/.ssh/askpass.allow, from 1Password. All three are encrypted because they
  # name internal infrastructure.
  sops.secrets = {
    "zsh/ssh-work".path = "${config.xdg.configHome}/zsh/ssh-work.zsh";
    "ssh/askpass" = {
      path = "${config.home.homeDirectory}/.ssh/askpass";
      mode = "0500";
    };
    "ssh/askpass-allow".path = "${config.home.homeDirectory}/.ssh/askpass.allow";
  };
  programs.zsh.initContent = lib.mkIf config.my.shell.enable ''
    [[ -r ${config.sops.secrets."zsh/ssh-work".path} ]] && source ${
      config.sops.secrets."zsh/ssh-work".path
    }
  '';

}
