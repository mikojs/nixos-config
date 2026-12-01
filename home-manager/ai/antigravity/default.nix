{
  ai,
  pkgs,
  miko,
  aiInitFiles,
  ...
}:
with builtins;
let
  statusline = import ./statusline.nix { inherit pkgs; };
  antigravity = head (filter (a: a.name == "antigravity") ai);
  basic = {
    statusLine = {
      type = "command";
      command = "${statusline}/bin/antigravity-statusline";
      enabled = true;
    };
  };
  # Like claude's, `settings` is a function `basic -> attrset`. Antigravity also writes this file
  # itself, so the result is merged into it rather than replacing it: keys it sets win (an array
  # is replaced whole), and keys it leaves out keep what the file holds.
  settings = if hasAttr "settings" antigravity then antigravity.settings basic else basic;
in
{
  home = {
    file =
      miko.getDocs [
        {
          filePath = "ai/antigravity";
          docs = ''
            # Antigravity

            Antigravity is an AI agent that brings the power of Gemini directly into your terminal.

            [Website](https://antigravity.google/)
          '';
        }
      ]
      // {
        ".gemini/GEMINI.md".source = "${aiInitFiles}/.gemini/GEMINI.md";
      };

    packages = with pkgs; [
      antigravity-cli
    ];
  };

  programs.fish.interactiveShellInit = ''
    set -l antigravity_settings ~/.gemini/antigravity-cli/settings.json

    # A terminal can start a shell per pane at once, so each one writes its own temporary file;
    # a shared one could be truncated by another shell just before the mv and leave the
    # settings empty.
    if test -f $antigravity_settings; and set -l antigravity_settings_tmp (${pkgs.coreutils}/bin/mktemp $antigravity_settings.XXXXXX)
      if jq --argjson settings '${toJSON settings}' '. * $settings' \
          $antigravity_settings > $antigravity_settings_tmp
        # jq prints nothing for an empty settings.json and still succeeds; writing that back
        # would keep the file empty, so an empty result is dropped.
        # An unchanged file is not rewritten, so concurrent shells mostly skip the mv.
        if not test -s $antigravity_settings_tmp; or ${pkgs.diffutils}/bin/cmp -s $antigravity_settings $antigravity_settings_tmp
          rm $antigravity_settings_tmp
        else
          mv $antigravity_settings_tmp $antigravity_settings
        end
      else
        rm -f $antigravity_settings_tmp
      end
    end
  '';
}
