inputs: final: prev:
with prev;
with prev.vimUtils;
let
  # legacyPackages uses nixpkgs-unstable's own default config
  # (allowUnfree = false), so unfree packages need their own import.
  unstableUnfree = import inputs.nixpkgs-unstable {
    inherit (prev) system;

    config.allowUnfree = true;
  };
in
{
  vimPlugins = vimPlugins // {
    sqls-nvim = import ./sqls-nvim.nix prev;
    vim-rzip = import ./vim-rzip.nix prev;
  };

  oxker = import ./oxker.nix prev;
  ntn = import ./ntn.nix prev;

  # FIXME: remove it after nixos upgrade > 26.05
  rtk = unstableUnfree.rtk;
  claude-code = unstableUnfree.claude-code;
  antigravity-cli = unstableUnfree.antigravity-cli;
  herdr-core = inputs.nixpkgs-unstable.legacyPackages.${prev.system}.herdr-core;
  herdr-desktop = inputs.nixpkgs-unstable.legacyPackages.${prev.system}.herdr-desktop;
  git = inputs.nixpkgs-unstable.legacyPackages.${prev.system}.git;
  docker-sbx = import ./docker-sbx.nix unstableUnfree;
}
