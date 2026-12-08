{
  pkgs,
  ...
}:
{
  miko.docs = {
    glow = ''
      # Glow

      Render markdown on the CLI.

      [Repository](https://github.com/charmbracelet/glow)
    '';
  };

  home = {
    packages = with pkgs; [
      glow
    ];
  };
}
