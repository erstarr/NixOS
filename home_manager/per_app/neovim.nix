# NeoVim is installed as a flatpak
{ config, ... }:


let
  dotDir = "${config.home.homeDirectory}/.config/NixOS_Config/dotfiles";
in {

  # TODO MAINTENANCE - neovim flatpak: keep in sync with /var/lib/flatpak/exports/share/applications/io.neovim.nvim.desktop
  # Need to link the file explicitly since flatpak lookup priority is different than host system packages
  xdg.dataFile."applications/io.neovim.nvim.desktop".source =
    config.lib.file.mkOutOfStoreSymlink "${dotDir}/neovim/desktopFile/io.neovim.nvim.desktop";


  # neovim config --- flatpak will link to this. It's troublesome to have it link to the nix store directly
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "${dotDir}/neovim/config";

}