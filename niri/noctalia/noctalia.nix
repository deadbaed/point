{
  pkgs ? import <nixpkgs> { },
  config,
}:
{
  home.packages = with pkgs; [
    gpu-screen-recorder
    networkmanagerapplet
  ];

  programs.noctalia = {
    enable = true;
    settings = ./config.toml;
  };
}
