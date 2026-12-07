## initial build

requires npins >= 0.4

```shell
nixos-rebuild switch -I nixpkgs=$(npins get-path nixos-unstable) -I nixos-config=machines/asahi/configuration.nix
```

## other builds

regular `nixos-rebuild switch |& nom`
