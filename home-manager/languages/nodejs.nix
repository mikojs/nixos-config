{
  language,
}:
{
  pkgs,
  ...
}:
with builtins;
let
  version = if hasAttr "version" language then "_${language.version}" else "";
in
{
  miko.docs = {
    nodejs = ''
      # Node.js

      An event-driven I/O framework for the V8 JavaScript engine.

      [Website](https://nodejs.org)
    '';

    yarn = ''
      # Yarn

      Fast, reliable, and secure dependency management for JavaScript.

      [Website](https://classic.yarnpkg.com/)

      ## Gotcha

      This is Yarn Classic (1.x). Run `yarn set version berry` in a project that needs Yarn 2+.
    '';
  };

  home = {
    packages = with pkgs; [
      pkgs."nodejs${version}"
      yarn
    ];
  };
}
