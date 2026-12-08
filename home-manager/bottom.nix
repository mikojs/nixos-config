{
  pkgs,
  ...
}:
{
  miko.docs = {
    bottom = ''
      # Bottom

      Yet another cross-platform graphical process/system monitor.

      [Repository](https://github.com/ClementTsang/bottom)

      ## Alias

      - `btm`: Run bottom.
    '';
  };

  home = {
    packages = with pkgs; [
      bottom
    ];
  };
}
