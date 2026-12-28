{ claude-desktop }:

final: prev:
let
  source = builtins.fromJSON (builtins.readFile ./source.json);
  base = (claude-desktop.overlays.default final prev).claude-desktop;
in
{
  claude-desktop = base.overrideAttrs (old: {
    inherit (source) version;

    src = final.fetchurl {
      url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${source.version}_amd64.deb";
      inherit (source) sha256;
    };

    buildInputs = old.buildInputs ++ [ final.pipewire ];

    preFixup = old.preFixup + ''
      gappsWrapperArgs+=(--add-flags "--password-store=gnome-libsecret")
    '';
  });
}
