_: {
  perSystem = {
    lib,
    system,
    ...
  }: let
    isLinux = lib.hasSuffix "-linux" system;
  in {
    treefmt.config = {
      programs = {
        actionlint.enable = isLinux;
        alejandra.enable = true;
        deadnix.enable = true;
        opa.enable = isLinux;
        prettier.enable = true;
        shellcheck.enable = true;
        shfmt.enable = true;
        statix.enable = true;
      };
    };
  };
}
