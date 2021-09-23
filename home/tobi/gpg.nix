{
    config = {
        services = {
            gpg-agent = {
                enable = true;
                enableSshSupport = true;
            };
        };
        programs = {
            # ssh.startAgent = false;
            gpg = {
                enable = true;
                scdaemonSettings = {
                    disable-ccid = false;
                };
            };
        };
    };
}