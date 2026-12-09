{
  lib,
  pkgs,
  ...
}:
with lib;
{
  imports = [
    ./nord.nix
    ./tide.nix
  ];

  miko.docs = {
    fish = ''
      # Fish

      Fish is a user-friendly command line shell.

      [Repository](https://github.com/fish-shell/fish-shell)
    '';

    nix = ''
      # Nix

      Nix is a package manager.

      [Repository](https://github.com/NixOS/nixpkgs)

      ## Alias

      - `nsf`: Run `nix-shell` with fish-shell.
    '';

    docker = ''
      # Docker

      Docker is used to run containers.

      [Repository](https://github.com/docker/cli)
      ${
        if pkgs.stdenv.hostPlatform.isDarwin then
          ''

            ## Gotcha

            We don't support it in MacOS. [Here](https://github.com/nix-darwin/nix-darwin/issues/112) are details.
            Please install it manually.
          ''
        else
          ""
      }
      ## Alias

      - `dsd`: Run `Docker system df`. Show docker disk usage.
    '';
  };

  programs.fish = with builtins; {
    enable = true;

    # FIXME: https://github.com/IlanCosman/tide/pull/626
    shellInit = ''
      set fish_key_bindings fish_default_key_bindings
    '';

    interactiveShellInit = ''
      # Disable Greeting
      set fish_greeting
    '';

    shellAliases = {
      dsd = "docker system df";
      nsf = ''nix-shell --run "SHELL=$SHELL; fish"'';
    };
  };
}
