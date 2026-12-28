{ pkgs, ... }:

{
  home.packages = [ (import ../packages/nixfm.nix { inherit pkgs; }) ];

  xdg.desktopEntries.nixfm = {
    name = "nixfm";
    genericName = "File Manager";
    comment = "Explorador de archivos Kirigami + KIO";
    exec = "nixfm %u";
    icon = "system-file-manager";
    terminal = false;
    categories = [
      "Qt"
      "System"
      "FileTools"
      "FileManager"
    ];
    mimeType = [ "inode/directory" ];
  };

  xdg.mimeApps.defaultApplications."inode/directory" = "nixfm.desktop";
}
