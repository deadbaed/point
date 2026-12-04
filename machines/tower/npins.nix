{
  config,
  lib,
  ...
}:

let
  sources = import ../../npins;
  pkgs = import sources."nixos-26.11" { };
in
# thank you https://piegames.de/dumps/pinning-nixos-with-npins-revisited/
{
  nix = {
    channel.enable = false;
    nixPath = [
      "nixpkgs=/etc/nixos/nixpkgs"
      "nixos-config=/home/phil/point/machines/tower/configuration.nix"
    ];
  };

  environment.etc = {
    "nixos/nixpkgs".source = builtins.storePath pkgs.path;
  };

  nixpkgs.overlays = [
    (final: prev: {
      pi-coding-agent =
        final.callPackage (import "${sources.nixpkgs-unstable}/pkgs/by-name/pi/pi-coding-agent/package.nix")
          { };
    })
  ];
}
