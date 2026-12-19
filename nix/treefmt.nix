_: {
  perSystem = {pkgs, ...}: {
    treefmt.config = {
      programs = {
        actionlint.enable = pkgs.stdenv.hostPlatform.isLinux;
        alejandra.enable = true;
        deadnix.enable = true;
        opa.enable = pkgs.stdenv.hostPlatform.isLinux;
        prettier.enable = true;
        shellcheck.enable = true;
        shfmt.enable = true;
        statix.enable = true;
      };
    };
  };
}
