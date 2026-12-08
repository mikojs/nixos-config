{
  config,
  lib,
  ...
}:
{
  options.miko.docs = lib.mkOption {
    type = lib.types.attrsOf lib.types.lines;
    default = { };
    description = ''
      Docs deployed to `~/.docs/<name>.md`. Definitions for the same name are joined, so
      another module can append to a doc it does not own with `lib.mkAfter`.
    '';
  };

  config.home.file = lib.mapAttrs' (
    # A Markdown viewer misrenders a doc without a trailing blank line.
    name: text: lib.nameValuePair ".docs/${name}.md" { text = text + "\n"; }
  ) config.miko.docs;
}
