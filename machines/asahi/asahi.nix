{
  config,
  lib,
  ...
}:
let
  sources = import ../../npins;
in
{
  imports = [ "${sources.nixos-apple-silicon}/apple-silicon-support" ];
  hardware.asahi.enable = true;
}
