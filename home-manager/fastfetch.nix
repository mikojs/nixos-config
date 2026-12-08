{
  pkgs,
  ...
}:
{
  miko.docs = {
    fastfetch = ''
      # Fastfetch

      A maintained, feature-rich and performance oriented, neofetch like system information tool.

      [Repository](https://github.com/fastfetch-cli/fastfetch)
    '';
  };

  home = {
    packages = with pkgs; [
      fastfetch
    ];
  };
}
