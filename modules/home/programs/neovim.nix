{ inputs, lib, ... }:

let
  textTypes = [
    "text/plain"
    "text/markdown"
    "text/x-c"
    "text/x-c++"
    "text/x-c++src"
    "text/x-c++hdr"
    "text/x-csrc"
    "text/x-chdr"
    "text/x-python"
    "text/x-java"
    "text/x-go"
    "text/x-rust"
    "text/x-javascript"
    "text/x-typescript"
    "text/x-html"
    "text/x-css"
    "application/json"
    "application/xml"
    "application/x-shellscript"
    "application/x-yaml"
    "text/x-cmake"
    "text/x-nix"
  ];
in
{
  imports = [ "${inputs.nvim-config}/nix/home.nix" ];

  xdg.desktopEntries.nvim-foot = {
    name = "Neovim (Foot)";
    genericName = "Text Editor";
    exec = "foot -e nvim %F";
    terminal = false;
    categories = [
      "Development"
      "Utility"
      "TextEditor"
    ];
    mimeType = textTypes;
  };

  xdg.mimeApps.defaultApplications = lib.genAttrs textTypes (_: "nvim-foot.desktop");
}
