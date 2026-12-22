{ config, pkgs, ... }:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
in
{
  programs.neovide.enable = true;
  programs.vscode = {
    enable = true;
    package = pkgs.vscodium;
    profiles.default.extensions = with pkgs.vscode-extensions; [
      vscodevim.vim
      wakatime.vscode-wakatime
    ];
  };
  home.packages =
    with pkgs;
    [
      localsend
      tor-browser
      mission-center
      opencloud-desktop
      opencloud-desktop-shell-integration-resources
      trgui-ng
      telegram-desktop
      newsflash
    ]
    ++ (
      if isLinux then
        with pkgs;
        [
          bitwarden-desktop
          wl-clipboard
          rufin
          fractal
          fluffychat
          zulip
          gajim
          tuba
          libreoffice
          gradia
        ]
      else
        [
        ]
    );
}
