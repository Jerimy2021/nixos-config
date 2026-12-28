{ pkgs, ... }:

{
  home.packages = with pkgs; [
    awscli2
    claude-code
    direnv
    gcc
    gnumake
    google-cloud-sdk
    lua-language-server
    neovim
    nix-direnv
    nodejs_22
    tree-sitter
  ];
}
