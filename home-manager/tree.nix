{
  pkgs,
  ...
}:
{
  miko.docs = {
    tree = ''
      # Tree

      tree is a directory listing program that makes it easy to display a directory tree.

      [Website](https://oldmanprogrammer.net/source.php?dir=projects/tree)
    '';
  };

  home = {
    packages = with pkgs; [
      tree
    ];
  };
}
