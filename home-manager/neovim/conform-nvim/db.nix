{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    pgformatter
  ];

  miko.neovim.conform = {
    support = [ "- `pgformatter`: Provides `pg_format`, which formats SQL." ];

    formatter = ''sql = { "pg_format" },'';
  };
}
