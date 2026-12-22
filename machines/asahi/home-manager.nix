{
  config,
  lib,
  pkgs,
  ...
}:

let
  sources = import ../../npins;
in
{
  imports = [
    (import "${sources.home-manager-unstable}/nixos")
    (import ../../niri/noctalia/noctalia-nixos.nix) # enable NixOS options useful for noctalia
  ];

  # home-manager
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;

  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "improved-tube" ];

  home-manager.users.phil =
    { config, pkgs, ... }:
    {
      imports = [
        ../../home.nix
        ../../home-gui.nix
        (import ../../niri { inherit config pkgs; })
        ../../personal-identities.nix
        ../../firefox.nix
      ];

      home.sessionVariables = {
        SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/rbw/ssh-agent-socket";
      };

      home.packages = with pkgs; [
      ];

      xdg.autostart = {
        enable = true;
        readOnly = true;
        entries = [
          "${pkgs.opencloud-desktop}/share/applications/opencloud.desktop"
          "${pkgs.librepods}/share/applications/me.kavishdevar.librepods.desktop"
          "${pkgs.bitwarden-desktop}/share/applications/bitwarden.desktop"
        ];
      };
    };
}
