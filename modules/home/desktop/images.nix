{ lib, ... }:

let
  imageTypes = [
    "image/png"
    "image/jpeg"
    "image/jpg"
    "image/gif"
    "image/webp"
    "image/svg+xml"
  ];
in
{
  xdg.mimeApps.defaultApplications = lib.genAttrs imageTypes (_: "imv.desktop");
}
