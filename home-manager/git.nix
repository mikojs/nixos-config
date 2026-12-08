{
  gitconfig,
  ...
}:
{
  pkgs,
  ...
}:
{
  miko.docs = {
    git = ''
      # Git

      Git is used to manage version control.

      [Repository](https://github.com/git/git)

      ## Alias

      - `d`: Show default `git diff` output.
      - `gr`: Show formatted git logs.
    '';

    "git/commitizen" = ''
      # Git commitizen

      Commitizen is used to manage commits.

      [Repository](https://github.com/commitizen/cz-cli)

      ```sh
      git cz
      ```
    '';

    "git/delta" = ''
      # Git delta

      A syntax-highlighting pager for git and diff output.

      [Repository](https://github.com/dandavison/delta)
    '';

    "git/serie" = ''
      # Git serie

      A rich git commit graph in your terminal.

      [Repository](https://github.com/lusingander/serie)

      ## Gotcha

      - `gr` (the `git` alias) purges local tags before running serie — serie
        errors out when there are too many tags.
    '';
  };

  home = {
    file.".czrc".text = ''
      {
        "path": "cz-conventional-changelog"
      }
    '';

    packages = with pkgs; [
      cz-cli
      delta
      serie
    ];
  };

  programs.git = {
    enable = true;

    settings = gitconfig // {
      init.defaultBranch = "main";
      pull.rebase = false;
      remote.origin.tagOpt = "--no-tags";

      # delta
      core.pager = "delta";
      interactive.diffFilter = "delta --color-only";
      delta.side-by-side = true;
      delta.navigate = true;
      delta.dark = true;
      mege.conflictStyle = "zdiff3";

      alias = {
        d = "-c pager.diff='less -R' diff";
        gr = "!f() { git tag -l | xargs -r git tag -d && serie \"$@\"; }; f";
      };
    };
  };
}
