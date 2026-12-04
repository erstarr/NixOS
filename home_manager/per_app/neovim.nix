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


  #IMPORTANT - flatpak note: the config file permission must use `xdg-config` so it's mapped correctly from WITHIN the sandbox (to ~/.var/app/appName/config/... -- the host side mapping is ~/.config/...)



  # TODO MAINTENANCE - mirror the neovim lines of /var/lib/flatpak/exports/share/applications/mimeinfo.cache (copy all lines that include "nvim.desktop" as they are)
  # This is because due to a custom .desktop file I'm using for neovim, flatpak's mimeapps.cache's neovim entries are ignored (since my custom .desktop file is higher priority)
  #    I can't put this in a dir home manger runs `update-desktop-database` either since flatpak's default .desktop entries are in priority 3 dir
  xdg.mimeApps.associations.added = {
      "application/x-shellscript" = "io.neovim.nvim.desktop;";
      "text/english" = "io.neovim.nvim.desktop;";
      "text/plain" = "com.visualstudio.code.desktop;io.neovim.nvim.desktop;org.kde.kate.desktop;";
      "text/x-c" = "io.neovim.nvim.desktop;";
      "text/x-c++" = "io.neovim.nvim.desktop;";
      "text/x-c++hdr" = "io.neovim.nvim.desktop;";
      "text/x-c++src" = "io.neovim.nvim.desktop;";
      "text/x-chdr" = "io.neovim.nvim.desktop;";
      "text/x-csrc" = "io.neovim.nvim.desktop;";
      "text/x-java" = "io.neovim.nvim.desktop;";
      "text/x-makefile" = "io.neovim.nvim.desktop;";
      "text/x-moc" = "io.neovim.nvim.desktop;";
      "text/x-pascal" = "io.neovim.nvim.desktop;";
      "text/x-tcl" = "io.neovim.nvim.desktop;";
      "text/x-tex" = "io.neovim.nvim.desktop;";
    };


}