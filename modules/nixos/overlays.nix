{ inputs, ... }:

{
  nixpkgs.overlays = [
    (import ../claude-desktop/overlay.nix { inherit (inputs) claude-desktop; })
    (final: prev: {
      claude-code =
        (import inputs.nixpkgs-claude {
          system = prev.stdenv.hostPlatform.system;
          config.allowUnfree = true;
        }).claude-code;
    })
  ];
}
