{ pkgs, lib }:
let
  # Assemble a node_modules dir for a plugin from its own package.json
  # (which deps) and package-lock.json (which URLs/hashes).
  # Only handles flat dependencies (none of ours have transitive deps);
  # extend by walking "node_modules/<dep>/node_modules/*" entries if needed.
  nodeModulesFor =
    pname: src:
    let
      pkg = builtins.fromJSON (builtins.readFile "${src}/package.json");
      lock = builtins.fromJSON (builtins.readFile "${src}/package-lock.json");
      dep =
        n:
        let
          e = lock.packages."node_modules/${n}";
        in
        {
          name = n;
          path = "${pkgs.runCommand "npm-${n}"
            {
              src = pkgs.fetchurl {
                url = e.resolved;
                hash = e.integrity;
              };
            }
            ''
              mkdir -p $out
              tar xzf $src --strip-components=1 -C $out
            ''
          }";
        };
    in
    pkgs.linkFarm "${pname}-node_modules" (map dep (builtins.attrNames (pkg.dependencies or { })));

  # Wrap a plugin with runtime npm dependencies.
  # copyPathToStore yields a writable store copy whose realpaths stay under
  # $out, so Node resolution from $out/src/*.ts finds $out/node_modules.
  # (buildNpmPackage/fetchNpmDeps do not work here: their prefetcher panics on
  # these lockfiles' dev entries that lack integrity hashes.)
  piNpmPackage =
    pname: src:
    let
      deps = nodeModulesFor pname src;
    in
    pkgs.runCommand pname { } ''
      cp -R ${pkgs.copyPathToStore src} $out
      chmod u+w $out
      ln -s ${deps} $out/node_modules
    '';

  my-pi-plugins = pkgs.fetchFromGitHub {
    owner = "lxl66566";
    repo = "my-pi-plugins";
    rev = "301769f512ab200f0498a35c011cfe777256e1ef";
    sha256 = "sha256-a+9TbfYCpsoF1uPw/vGD5o9kc3t+0w5vlG2Ym3aLlj0=";
  };

  plugins = {
    pi-catppuccin = pkgs.fetchFromGitHub {
      owner = "sherif-fanous";
      repo = "pi-catppuccin";
      rev = "8074c2df9d2f8e3126e610b7d36286dd119615ba";
      sha256 = "sha256-jIWPT6hFADhhZsEiahAnEwc8NR9I9RvIBehYBHrNjBo=";
    };

    pi-wakatime = piNpmPackage "pi-wakatime" (
      pkgs.fetchFromGitHub {
        owner = "ttttmr";
        repo = "pi-wakatime";
        rev = "c5e82040aea0a78aba176dc6646d5eedb0f22888";
        sha256 = "sha256-EDNJa+ELvfP4BAIPKDSOfpNMO+C5jEb5VAU6KetEYxU=";
      }
    );

    pi-notify = pkgs.fetchFromGitHub {
      owner = "ferologics";
      repo = "pi-notify";
      rev = "fa156fec70bee0f11fe3a407d5183ee98b56b783";
      sha256 = "sha256-T+SnYvPcfHEDThPgsX6E/vAxg3ZU0h8vCg9VlITRnHw=";
    };

    pi-footer = piNpmPackage "pi-footer" (
      pkgs.fetchFromGitHub {
        owner = "wobondar";
        repo = "pi-footer";
        rev = "bafd29ff4e128d1c6bca76cf7718d01f3beab7a7";
        sha256 = "sha256-ob6uUD4RcgsPEkd/HWAlVi4JxDGblX124rtqsFCHA6Q=";
      }
    );

    pi-opencode-usage = pkgs.fetchFromGitHub {
      owner = "deadbaed";
      repo = "pi-opencode-usage";
      rev = "ee72b24557a45b8ab739641617b76b3607554f14";
      sha256 = "sha256-Y/33fyJgfkrpVqSW6PAenXZBiCw3ceu/QCBwCVTXWfc=";
    };

    pi-reuse-model = "${my-pi-plugins}/packages/pi-reuse-model";
  };

  # Collect all plugins under one store dir with clean subdirectory names
  # (e.g. $out/pi-footer). Pi labels directory packages from the last few
  # unique path segments, so nesting under named subdirs hides the store hash.
  piPlugins = pkgs.runCommand "pi-plugins" { } ''
    mkdir -p $out
    ${lib.concatStringsSep "\n" (
      lib.mapAttrsToList (n: p: ''
        cp -R ${p} $out/${n}
      '') plugins
    )}
  '';
in
{
  inherit piPlugins;
}
