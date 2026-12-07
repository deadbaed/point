{
  pkgs ? import <nixpkgs> { },
  config,
}:
{
  home.packages = with pkgs; [
    gpu-screen-recorder
  ];

  programs.noctalia = {
    enable = true;
    settings = ./config.toml;
  };
}
