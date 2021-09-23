{ pkgs, ... }:
let 
    environment.pathsToLink = [ "/share/zsh" ];
in
{
    config = {        
        programs.zsh = {
            enable = true;
            enableAutosuggestions = true;
            enableCompletion = true;
            dirHashes = {
                docs = "$HOME/Documents";
                dl = "$HOME/Downloads";
            };
            oh-my-zsh = {
                enable = true;
                plugins = [ "git" "sudo" "docker" "docker-compose" "zsh-completions" "systemd" "systemadmin" "kubectl" ];
                theme = "cloud";
            };
            plugins = [
                {
                    name = "zsh-autosuggestions";
                    src = pkgs.fetchFromGitHub {
                        owner = "zsh-users";
                        repo = "zsh-autosuggestions";
                        rev = "v0.7.0";
                        sha256 = "1g3pij5qn2j7v7jjac2a63lxd97mcsgw6xq6k5p7835q9fjiid98";
                    };
                }
                {
                    name = "zsh-autosuggestions";
                    src = pkgs.fetchFromGitHub {
                        owner = "zsh-users";
                        repo = "zsh-syntax-highlighting";
                        rev = "0.7.1";
                        sha256 = "03r6hpb5fy4yaakqm3lbf4xcvd408r44jgpv4lnzl9asp4sb9qc0";
                    };
                }
            ];
        };
    };
}