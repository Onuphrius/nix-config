{
  description = "Dendritic NixOS configuration";

  outputs =
    {self, ...}@args:
    let
      inputs = (import ./.tack) { /* wiring from tack */ };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
