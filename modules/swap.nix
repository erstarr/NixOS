{
  lib,
  vmMode,
  ...
}:

{

  # Swap partition set in disko flake
  # Swap file created here
  swapDevices = [
    {
      device = "/.swapvol/swapfile";
      # 8 GiB and 64Gib
      size = if vmMode then 8*1024 else 64*1024;
      # IMPORTANT: this will break hibernate
      discardPolicy = "once";

    }
  ];



  #ZRam - Not using it --- Don't use with zswap in any case
  zramSwap.enable = false;
  
  # ZSwap

  boot.zswap = {
    enable = true;
    acceptThresholdPercent = 90;
    shrinkerEnabled = true;
    maxPoolPercent = 20; # kernel default is 20 but extra 5 should work fror better build performance with nix
    # compressor = zstd; # Default - Let nix choose
    # zpool = zsmalloc; # Let nix choose

  };

}