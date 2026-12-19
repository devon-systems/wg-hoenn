_: {
  perSystem = {
    lib,
    pkgs,
    ...
  }: let
    rootLock = builtins.fromJSON (builtins.readFile ../flake.lock);
    lockNodes = rootLock.nodes;
    rootInputs = lockNodes.root.inputs;

    scaffoldingInputs = [
      "flake-parts"
      "import-tree"
      "treefmt-nix"
    ];

    scaffoldingFailures = lib.concatLists (lib.mapAttrsToList (
        inputName: nodeId: let
          node = lockNodes.${nodeId};
          subInputs = node.inputs or {};
        in
          lib.concatMap (
            scaffolding:
              lib.optional (
                inputName
                != scaffolding
                && subInputs ? ${scaffolding}
                && subInputs.${scaffolding} != [scaffolding]
              )
              "flake.lock: ${inputName}.inputs.${scaffolding} must follow ${scaffolding}"
          )
          scaffoldingInputs
      )
      rootInputs);

    flakePartsNode = lockNodes.${rootInputs.flake-parts};
    nixpkgsLibFollowsFailures =
      lib.optional ((flakePartsNode.inputs.nixpkgs-lib or null) != ["nixpkgs"])
      "flake.lock: flake-parts.inputs.nixpkgs-lib must follow root nixpkgs";

    failures = scaffoldingFailures ++ nixpkgsLibFollowsFailures;
  in {
    checks.flake-lock-hygiene = pkgs.runCommand "flake-lock-hygiene" {} (
      if failures == []
      then ''touch "$out"''
      else ''
        printf '%s\n' ${lib.escapeShellArgs failures} >&2
        exit 1
      ''
    );
  };
}
