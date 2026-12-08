{
  pkgs,
  ...
}:
{
  miko.docs = {
    oxker = ''
      # Oxker

      A simple tui to view & control docker containers.

      [Repository](https://github.com/mrjackwills/oxker)
    '';
  };

  home = {
    packages = with pkgs; [
      oxker
    ];
  };
}
