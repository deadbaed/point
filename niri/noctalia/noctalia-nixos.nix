{
  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  # plugins
  programs.librepods.enable = true;
  users.users.phil.extraGroups = [ "librepods" ];
}
