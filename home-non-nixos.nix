{ config, pkgs, ... }:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
in
{
  home.username = "phil";
  home.homeDirectory = (if isDarwin then /Users else /home) + "/${config.home.username}";
}
