{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    nixfmt
  ];

  miko.neovim.conform = {
    support = [ "- `nixfmt`: Formats Nix." ];

    formatter = ''nix = { "nixfmt" },'';
  };
}
