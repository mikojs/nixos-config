{
  pkgs,
  ...
}:
{
  miko.docs = {
    "ai/obsidian" = ''
      # Obsidian

      Powerful knowledge base that works on top of a local folder of plain text Markdown files.

      [Website](https://obsidian.md)
    '';
  };

  home = {
    packages = [
      pkgs.obsidian
    ];
  };
}
