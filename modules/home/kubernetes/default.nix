# kubectl + kubie, a curated set of kubectl aliases, and the kubie/kf helpers
# in kubernetes.zsh.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.kubernetes;

  # Bundles -> one ~/.kube/<context>.yaml per context. Context names only
  # exist inside the (encrypted) bundles, never in this repo. Files from an
  # earlier run whose context is gone are removed.
  kubeconfig-split = pkgs.writeShellScript "kubeconfig-split" ''
    set -euo pipefail
    PATH=${
      lib.makeBinPath [
        pkgs.kubectl
        pkgs.coreutils
      ]
    }
    dir="$HOME/.kube"
    state="${config.xdg.stateHome}/kubeconfig-split/managed"
    mkdir -p "$dir" "$(dirname "$state")"
    written=()
    for bundle in ${lib.escapeShellArgs cfg.kubeconfigBundles}; do
      # Any failure must stop here: the cleanup below would otherwise delete
      # every file of the previous run. (A failing command inside `for ... in
      # $(...)` doesn't trip set -e, so read the contexts on their own line.)
      if [ ! -r "$bundle" ]; then
        echo "kubeconfig-split: cannot read $bundle" >&2
        exit 1
      fi
      ctxs=$(kubectl --kubeconfig "$bundle" config get-contexts -o name)
      for ctx in $ctxs; do
        f="$dir/$ctx.yaml"
        tmp=$(mktemp "$dir/.split.XXXXXX") # dot file: kubie skips those
        kubectl --kubeconfig "$bundle" config view --flatten --minify --context "$ctx" >"$tmp"
        chmod 600 "$tmp"
        mv -f "$tmp" "$f"
        written+=("$f")
      done
    done
    if [ -f "$state" ]; then
      while read -r f; do
        keep=0
        for w in "''${written[@]}"; do [ "$w" = "$f" ] && keep=1; done
        [ $keep -eq 1 ] || rm -f "$f"
      done <"$state"
    fi
    printf '%s\n' "''${written[@]}" >"$state"
  '';
in
{
  options.my.kubernetes = {
    enable = lib.mkEnableOption "Kubernetes CLI tooling";

    kubeconfigBundles = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = lib.literalExpression ''[ config.sops.secrets."kube/work".path ]'';
      description = ''
        Runtime paths of kubeconfigs with several contexts (usually sops
        secrets). After sops-nix decrypts them, each context is written to
        ~/.kube/<context>.yaml (0600) for kubie.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      kubectl
      kubie

      argocd
      k9s
      kind
      krew
      krr
      kube-capacity
      kubectl-neat
      kubectl-tree
      kubectl-view-secret
      kubefwd
      kubelogin-oidc
      kubernetes-helm
      # minikube also ships a bin/kubectl; the real one above wins.
      (lib.lowPrio minikube)
      stern

      # `kubectl view-secret <TAB>`: kubectl completes plugins through a
      # kubectl_complete-<plugin> executable; the plugin is a cobra CLI.
      (pkgs.writeShellScriptBin "kubectl_complete-view_secret" ''
        exec ${lib.getExe' pkgs.kubectl-view-secret "kubectl-view_secret"} __complete "$@"
      '')
    ];

    # Names follow ahmetb/kubectl-aliases: k + verb (g/d/rm/...) + resource
    # (po/dep/sts/svc/ing/cm/sec/no/ns) + flags (oyaml/owide/w).
    programs.zsh.shellAliases = {
      k = "kubectl";
      ksys = "kubectl --namespace=kube-system";

      ka = "kubectl apply --recursive -f";
      kex = "kubectl exec -i -t";
      klo = "kubectl logs -f";
      kpf = "kubectl port-forward";

      kg = "kubectl get";
      kd = "kubectl describe";
      krm = "kubectl delete";

      kgpo = "kubectl get pods";
      kgpoowide = "kubectl get pods -o wide";
      kgpow = "kubectl get pods --watch";
      kgdep = "kubectl get deployment";
      kgsts = "kubectl get statefulset";
      kgsvc = "kubectl get service";
      kging = "kubectl get ingress";
      kgcm = "kubectl get configmap";
      kgsec = "kubectl get secret";
      kgno = "kubectl get nodes";
      kgns = "kubectl get namespaces";
      kgoyaml = "kubectl get -o=yaml";

      kdpo = "kubectl describe pods";
      kddep = "kubectl describe deployment";

      kns = "kubie ns";
      kubens = "kubie ns";
      kubectx = "kubie ctx";
    };

    # Oh My Zsh's full kubectl alias set and cached completion, on top of the
    # curated aliases above (which match its names).
    programs.zsh.plugins = [
      {
        name = "omz-kubectl";
        src = pkgs.oh-my-zsh;
        file = "share/oh-my-zsh/plugins/kubectl/kubectl.plugin.zsh";
      }
    ];

    programs.zsh.initContent = ''
      source ${./kubernetes.zsh}
    '';

    home.file.".kube/kubie.yaml".source = ./kubie.yaml;

    systemd.user.services.kubeconfig-split = lib.mkIf (cfg.kubeconfigBundles != [ ]) {
      Unit = {
        Description = "Split kubeconfig bundles into one file per context";
        # Requires: if decrypting failed, don't run (and don't clean up).
        Requires = [ "sops-nix.service" ];
        After = [ "sops-nix.service" ];
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${kubeconfig-split}";
      };
      # sops-nix is restarted on every switch; this runs after it each time.
      Install.WantedBy = [ "sops-nix.service" ];
    };
  };
}
