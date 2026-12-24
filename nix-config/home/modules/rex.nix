{ ... }:

{
  programs.rex = {
    enable = true;
    # Keep SSH fallback/ssh config integration off for now.
    sshGuard = false;
  };
  services.rex = {
    enable = true;
    # Sessions launched by rex.server inherit the service's environment, not
    # the rexia client's or the interactive shell's.
    environment = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };
}
