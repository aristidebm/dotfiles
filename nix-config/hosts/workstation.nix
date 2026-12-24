{ ... }:

{
  imports = [ ../hardware-configuration.nix ];
  nix.settings = {
    extra-substituters = [ "https://hackr.snowstead.com/rexia" ];
    extra-trusted-public-keys = [
      "snowstead-1-189-01a29cc9-9b94-7159-a6fb-5da51f637d88:jnFq/VmcVbV+rigVh/kJF512EIuFDtGVLwM9pPwzLUI="
    ];
  };
  system.stateVersion = "25.11";
}
