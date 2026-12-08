{ languages }:
{
  config,
  lib,
  pkgs,
  miko,
  ...
}:
with lib;
with builtins;
let
  cfg = config.miko.neovim.conform;
in
{
  # The module system merges list definitions from imports in reverse, so reverse to keep
  # the language order in the docs and in the conform.nvim config.
  imports = reverseList (
    filter pathExists (
      lists.unique (
        map (
          l: if l.language == "postgresql" || l.language == "sqlite" then ./db.nix else ./${l.language}.nix
        ) languages
      )
    )
  );

  options.miko.neovim.conform = {
    support = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Lines listing the support packages in the conform.nvim docs.";
    };

    init = mkOption {
      type = types.lines;
      default = "";
      description = "Lua run before `require(\"conform\").setup`.";
    };

    formatter = mkOption {
      type = types.lines;
      default = "";
      description = "Entries of `formatters_by_ft` in the conform.nvim setup.";
    };
  };

  config = {
    home.file = miko.getDocs [
      {
        filePath = "neovim/conform-nvim";
        docs = ''
          # Neovim conform.nvim

          Conform.nvim is a formatter plugin for Neovim.

          [Repository](https://github.com/stevearc/conform.nvim)

          ## Keybindings

          | Description                        | Key           |
          | ---                                | ---           |
          | Toggle autoformat for all files    | `<leader>ccT` |
          | Toggle autoformat for current file | `<leader>cct` |
          ${
            if length cfg.support <= 0 then
              ""
            else
              ''

                ## Support packages

                ${concatStringsSep "\n" cfg.support}
              ''
          }
        '';
      }
    ];

    programs.neovim.plugins =
      with pkgs.vimPlugins;
      with builtins;
      [
        {
          plugin = conform-nvim;
          type = "lua";
          config = ''
            ${cfg.init}

            require("conform").setup({
              formatters_by_ft = {
                ${cfg.formatter}
              },
              format_on_save = function(bufnr)
                if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
                  return
                end

                return { timeout_ms = 500, lsp_format = "fallback" }
              end,
            })

            require("which-key").add({
              { "<leader>ccT", function() vim.g.disable_autoformat = not vim.g.disable_autoformat end, desc = "Toggle autoformat for all files" },
              {
                "<leader>cct",
                function() vim.b[vim.api.nvim_get_current_buf()].disable_autoformat = not vim.b[vim.api.nvim_get_current_buf()].disable_autoformat end,
                desc = "Toggle autoformat for current file"
              },
            })
          '';
        }
      ];
  };
}
