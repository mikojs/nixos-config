{
  pkgs,
  ...
}:
{
  miko.docs = {
    somo = ''
      # Somo

      Somo is a human-friendly alternative to netstat for socket and port monitoring on Linux and macOS.

      [Repository](https://github.com/theopfr/somo)
    '';
  };

  home = {
    packages = with pkgs; [
      somo
    ];
  };
}
