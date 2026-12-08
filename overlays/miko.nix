{
  lib,
  pkgs,
}:
with lib;
with builtins;
{
  getDocs =
    docs:
    (foldl' (
      result:
      { filePath, docs }:
      let
        name = last (splitString "/" filePath);
        note = if hasAttr "${name}-note" pkgs then pkgs."${name}-note" else "";
      in
      result
      // {
        ".docs/${filePath}.md".text = concatStrings (
          map (line: "${line}\n") (
            filter (line: line != "") [
              docs
              note
            ]
          )
        );
      }
    ) { } docs);
}
