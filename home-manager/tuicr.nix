{
  pkgs,
  ...
}:
{
  miko.docs = {
    tuicr = ''
      # tuicr

      A code review TUI with vim keybindings: review any diff like a GitHub pull request, right from your terminal.

      [Repository](https://github.com/agavra/tuicr)

      ```sh
      tuicr -w
      tuicr -r main..HEAD
      tuicr pr ...
      ```
    '';
  };

  home = {
    packages = with pkgs; [
      tuicr
    ];
  };
}
