{ aiInitFiles, ... }:
{
  pkgs,
  ...
}:
{
  miko.docs = {
    "ai/claude-code" = ''
      # Claude Code

      Claude Code is an AI agent that brings the power of Claude directly into your code.

      [Repository](https://github.com/anthropics/claude-code)
    '';
  };

  home = {
    file = {
      ".claude/settings.json".source = "${aiInitFiles}/.claude/settings.json";
      ".claude/RTK.md".source = "${aiInitFiles}/.claude/RTK.md";
      ".claude/CLAUDE.md".source = "${aiInitFiles}/.claude/CLAUDE.md";
    };

    packages = with pkgs; [
      claude-code
    ];
  };
}
