{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    rustfmt
  ];

  miko.neovim.conform = {
    support = [ "- `rustfmt`: Formats Rust." ];

    formatter = ''rust = { "rustfmt" },'';
  };
}
