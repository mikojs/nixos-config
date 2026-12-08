{
  pkgs,
  ...
}:
{
  miko.docs = {
    jless = ''
      # JLess

      Jless is a less-like pager for JSON files.

      [Repository](https://github.com/PaulJuliusMartinez/jless)
    '';
  };

  home = {
    packages = with pkgs; [
      jless
    ];
  };
}
