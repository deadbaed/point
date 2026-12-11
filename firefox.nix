{ config, pkgs, ... }:
let
  sources = import ./npins;
  nur = import sources.nur {
    nurpkgs = pkgs;
    pkgs = pkgs;
  };

  mwmbl-web-crawler = pkgs.stdenvNoCC.mkDerivation {
    pname = "mwmbl-web-crawler";
    version = "0.8";
    src = pkgs.fetchurl {
      url = "https://addons.mozilla.org/firefox/downloads/file/4536698/mwmbl_web_crawler-0.8.xpi";
      sha256 = "sha256-LPhEuG5CJFw+hyV82nraf+sCUyaLuVgbdOo+nBxLXY4=";
    };
    nativeBuildInputs = [ pkgs.unzip ];
    dontBuild = true;
    dontUnpack = true;
    installPhase = ''
      runHook preInstall
      mkdir -p $out
      unzip -q $src -d $out
      runHook postInstall
    '';
  };
in
{
  programs.firefox = {
    enable = true;
    configPath = "${config.xdg.configHome}/mozilla/firefox";
    profiles."phil" = {
      storeId = "b9dfce64";

      search = {
        force = true;
        default = "ddg";
        privateDefault = "ddg";
        order = [
          "ddg"
          "wikipedia"
          "crates-io"
          "nixos"
          "nixos-options"
          "google"
        ];
        engines = {
          # Built-in engines (ids come from Firefox itself).
          ddg = { };
          google = {
            metaData.alias = "@g";
          };
          wikipedia = {
            metaData.alias = "@w";
          };

          # Custom engines.
          "crates-io" = {
            name = "crates.io";
            urls = [
              { template = "https://crates.io/search?q={searchTerms}"; }
            ];
            definedAliases = [ "@cr" ];
          };
          "nixpkgs" = {
            name = "nixpkgs";
            urls = [
              {
                template = "https://search.nixos.org/packages";
                params = [
                  {
                    name = "type";
                    value = "packages";
                  }
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            definedAliases = [ "@n" ];
          };
          "nix options" = {
            name = "nix options";
            urls = [
              {
                template = "https://search.nixos.org/options";
                params = [
                  {
                    name = "channel";
                    value = "unstable";
                  }
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
            definedAliases = [ "@no" ];
          };
        };
      };

      settings = {
        # --- Startup & UI -------------------------------------------------
        "browser.startup.page" = 3; # 1 = homepage, 3 = restore previous sessions
        "browser.startup.homepage" = "about:blank";
        "startup.homepage_welcome_url" = "about:blank";
        "browser.aboutConfig.showWarning" = false;
        "browser.toolbars.bookmarks.visibility" = "always";
        "browser.tabs.loadInBackground" = true;
        "browser.tabs.warnOnClose" = false;

        # --- Search --------------------------------------------------------
        "keyword.enabled" = true; # use the address bar as a search bar
        "browser.urlbar.suggest.searches" = true;
        "browser.search.suggest.enabled" = true;

        # --- Privacy -------------------------------------------------------
        "privacy.trackingprotection.enabled" = true;
        "privacy.trackingprotection.socialtracking.enabled" = true;
        "dom.security.https_only_mode" = true;
        "privacy.donottrackheader.enabled" = true;
        "network.cookie.cookieBehavior" = 4; # block third-party cookies cross-site
        "browser.sessionstore.privacy_level" = 1; # don't restore form data
        "privacy.clearOnShutdown_v2.historyFormDataAndDownloads" = false;

        # --- Passwords & sync ----------------------------------------------
        "signon.rememberSignons" = false; # Bitwarden instead
        "extensions.pocket.enabled" = false;

        # --- UX niceties ----------------------------------------------------
        "general.smoothScroll" = true;
        "intl.accept_languages" = "en-US,en,fr-FR,fr,ru-RU,ru";
        "browser.download.useDownloadDir" = false; # always ask where to save
        "full-screen-api.warning.delay" = 0;
        "media.autoplay.blocking_policy" = 2; # block autoplay with sound

        # --- Translations ---------------------------------------------------
        # Never offer auto-translation for these languages (comma-separated language codes)
        "browser.translations.neverTranslateLanguages" = "en,fr,ru";
        # Don't auto-popup the translation bar on pages in translatable languages
        "browser.translations.automaticallyPopup" = false;
      };

      bookmarks = {
        # overwrites existing bookmarks, required by an assertion
        force = true;
        settings = [
          # A folder that will appear as the bookmarks toolbar.
          # Note: folders are entries with a `bookmarks` list (no `type` field),
          # "separator" is a valid list element, and leaf entries need `url`.
          {
            name = "Links";
            toolbar = true;
            bookmarks = [
              {
                name = "NixOS";
                url = "https://nixos.org";
              }
              "separator"
              {
                name = "Home Manager options";
                url = "https://mip.mrpoudru.nix.c3z.host/options.html?q=firefox";
                keyword = "hmo"; # shortcut you can type in the url bar
                tags = [ "nix" ];
              }
            ];
          }
        ];
      };

      containersForce = true;

      # Firefox's built-in default containers, as defined in
      # toolkit/components/contextualidentity/ContextualIdentityService.sys.mjs (_userIdentities)
      containers = {
        personal = {
          name = "Personal";
          id = 1;
          color = "blue";
          icon = "fingerprint";
        };
        work = {
          name = "Work";
          id = 2;
          color = "orange";
          icon = "briefcase";
        };
        banking = {
          name = "Banking";
          id = 3;
          color = "green";
          icon = "dollar";
        };
        shopping = {
          name = "Shopping";
          id = 4;
          color = "pink";
          icon = "cart";
        };
      };

      extensions = {
        force = true; # manage extensions declaratively
        packages = with nur.repos.rycee.firefox-addons; [
          # note: attribute names follow the addon pname, not the AMO slug
          bitwarden
          consent-o-matic
          facebook-container
          privacy-badger
          single-file
          vimium
          snowflake
          improved-tube
          old-reddit-redirect
          mwmbl-web-crawler
        ];
        #settings."uBlock0@raymondhill.net".settings = {
        #  selectedFilterLists = [
        #    "ublock-filters"
        #    "ublock-badware"
        #    "ublock-privacy"
        #    "ublock-unbreak"
        #    "ublock-quick-fixes"
        #  ];
        #};
      };
    };
  };
}
