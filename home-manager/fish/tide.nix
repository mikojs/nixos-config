{
  pkgs,
  ...
}:
{
  miko.docs = {
    "fish/tide" = ''
      # Fish tide

      Tide is the ultimate Fish prompt.

      [Repository](https://github.com/IlanCosman/tide)
    '';
  };

  programs.fish.plugins = with pkgs.fishPlugins; [
    {
      name = "tide";
      src = tide.src;
    }
  ];
}
