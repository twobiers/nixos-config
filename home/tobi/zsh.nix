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
                plugins = [ "git" "sudo" "docker" "docker-compose" ];
                theme = "cloud";
            };
            #plugins = [
            #    {
            #        name = "zsh-autosuggestions";
            #        src = pkgs.fetchFromGitHub {
            #            owner = "zsh-users";
            #            repo = "zsh-autosuggestions";
            #            rev = "v0.7.0";
            #            sha256 = "0z6i9wjjklb4lvr7zjhbphibsyx51psv50gm07mbb0kj9058j6kc";
            #        };
            #    }
            #];
            zplug = {
                enable = true;
                plugins = [
                    {
                        name = "zsh-users/zsh-autosuggestions";
                    }
                    {
                        name = "zsh-users/zsh-syntax-highlighting";
                    }
                ];
            };
        };
    };
}