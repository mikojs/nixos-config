{
  pkgs,
  ...
}:
{
  miko.docs = {
    jq = ''
      # JQ

      JQ is a lightweight and flexible command-line JSON processor.

      [Repository](https://github.com/stedolan/jq)
    '';
  };

  home = {
    packages = with pkgs; [
      jq
    ];
  };
}
