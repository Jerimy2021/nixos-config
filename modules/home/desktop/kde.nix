{ lib, pkgs, ... }:

let
  applicationsMenu = pkgs.runCommand "applications-menu" { } ''
    mkdir -p $out/etc/xdg/menus
    cp ${../../kde-integration/applications.menu} $out/etc/xdg/menus/applications.menu
  '';
in
{
  home.packages = [
    applicationsMenu
  ]
  ++ (with pkgs.kdePackages; [
    ark
    kimageformats
    kio-extras
    kservice
    qt6ct
  ]);

  home.sessionVariables.QT_QPA_PLATFORMTHEME = "qt6ct";

  home.activation.rebuildKSycoca = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.kdePackages.kservice}/bin/kbuildsycoca6 --noincremental
  '';

  xdg.configFile = {
    "kdeglobals".source = ../../kde-integration/kdeglobals;
    "qt6ct/qt6ct.conf".source = ../../kde-integration/qt6ct.conf;
  };
}
