{
  language,
}:
{
  pkgs,
  ...
}:
{
  miko.docs = {
    sqlite = ''
      # SQLite

      Self-contained, serverless, zero-configuration, transactional SQL database engine.

      [Website](https://www.sqlite.org/)
    '';

    litecli = ''
      # Litecli

      A command-line interface for SQLite.

      [Repository](https://github.com/dbcli/litecli)
    '';
  };

  home = {
    packages = with pkgs; [
      sqlite
      litecli
    ];
  };
}
