_: {
  perSystem = {
    lib,
    pkgs,
    system,
    ...
  }: let
    isLinux = lib.hasSuffix "-linux" system;
    ciPolicySource = lib.fileset.toSource {
      root = ../.;
      fileset = lib.fileset.unions [
        ../.github/workflows
        ../policy/ci
      ];
    };
    astGrepSource = lib.fileset.toSource {
      root = ../.;
      fileset = lib.fileset.unions [
        ../flake.nix
        ../network.nix
        ../policy/ast-grep
        (lib.fileset.fileFilter (file: file.hasExt "nix") ../modules)
        (lib.fileset.fileFilter (file: file.hasExt "nix") ./.)
      ];
    };
    scriptsSource = lib.fileset.toSource {
      root = ../.;
      fileset = ../scripts;
    };
  in {
    checks.ci-policy =
      pkgs.runCommand "ci-policy" {
        nativeBuildInputs =
          [pkgs.conftest]
          ++ lib.optional isLinux pkgs.zizmor;
      } ''
        cd ${ciPolicySource}
        conftest verify --policy policy/ci
        conftest test --combine --policy policy/ci .github/workflows/*.yml
        ${lib.optionalString isLinux "zizmor --offline .github/workflows"}
        touch "$out"
      '';

    checks.ast-grep =
      pkgs.runCommand "ast-grep" {
        nativeBuildInputs = [pkgs.ast-grep];
      } ''
        cd ${astGrepSource}
        ast-grep test --config policy/ast-grep/sgconfig.yml --skip-snapshot-tests
        ast-grep scan --config policy/ast-grep/sgconfig.yml flake.nix network.nix modules nix
        touch "$out"
      '';

    checks.scripts-typecheck =
      pkgs.runCommand "scripts-typecheck" {
        nativeBuildInputs = [pkgs.ty];
      } ''
        cd ${scriptsSource}
        ty check --python-version 3.13 --python ${pkgs.python3}/bin/python scripts
        touch "$out"
      '';
  };
}
