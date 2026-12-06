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
in
{
  options.my.kubernetes.enable = lib.mkEnableOption "Kubernetes CLI tooling";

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
      minikube
      stern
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
  };
}
