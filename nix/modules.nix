{lib, ...}: {
  options.flake.darwinModules = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.deferredModule;
    default = {};
  };
  config.flake = {
    lib.network = import ../network.nix;
    nixosModules = {
      default = ../modules/client.nix;
      client = ../modules/client.nix;
      hub = ../modules/hub.nix;
      lan = ../modules/lan.nix;
    };
    darwinModules.default = ../modules/darwin.nix;
  };
}
