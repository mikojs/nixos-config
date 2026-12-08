{
  pkgs,
  ...
}:
{
  miko.docs = {
    gh = ''
      # GH

      GitHub CLI is used to login to GitHub and control repositories.

      [Repository](https://github.com/cli/cli)
    '';

    "gh/poi" = ''
      # GH gh-poi

      Safely clean up your local branches.

      [Repository](https://github.com/seachicken/gh-poi)
    '';
  };

  programs.gh = {
    enable = true;
    extensions = with pkgs; [
      gh-poi
    ];
  };
}
