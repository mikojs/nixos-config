{ language }:
{
  pkgs,
  ...
}:
with builtins;
let
  version = if hasAttr "version" language then "_${language.version}" else "";
in
{
  miko.docs = {
    postgresql = ''
      # PostgreSQL

      Powerful, open source object-relational database system.

      [Website](https://www.postgresql.org)
    '';

    pgcli = ''
      # PGcli

      A command-line interface for PostgreSQL.

      [Repository](https://github.com/dbcli/pgcli)
    '';
  };

  home = {
    packages = with pkgs; [
      pkgs."postgresql${version}"
      pgcli
    ];
  };

  xdg.configFile."pgcli/config".text = ''
    [main]
    use_local_timezone = False
    keyring = False
  '';
}
