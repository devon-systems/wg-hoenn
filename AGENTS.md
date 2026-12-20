# wg-hoenn

Validate changes with `nix fmt` and `nix flake check`.
Keep runtime private-key paths out of this repo (`wg-hoenn.privateKeyFile` only) and never deploy or force consumer reconciliation to test.
Peer changes require updating the flake lock in both Hoenn and Sinnoh.
