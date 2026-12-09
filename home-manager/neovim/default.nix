{
  languages,
  ...
}:
{
  lib,
  pkgs,
  ...
}:
with builtins;
let
  treesitterPlugins = pkgs.vimPlugins.nvim-treesitter.withPlugins (
    p:
    lib.lists.unique (
      foldl' (
        result: l:
        if l.language == "nodejs" then
          result
          ++ [
            p.javascript
            p.typescript
            p.tsx
          ]
        else if l.language == "postgresql" || l.language == "sqlite" then
          result ++ [ p.sql ]
        else
          result ++ [ p.${l.language} ]
      ) [ ] languages
    )
  );
in
{
  # The module system merges list definitions from imports in reverse, and the plugin
  # configs in init.lua follow programs.neovim.plugins, so reverse to keep this order.
  imports = lib.reverseList (
    [
      # Colorschema
      ./onenord-nvim.nix
      # UI
      ./lualine-nvim.nix
      # Lsp
      (import ./nvim-cmp { inherit languages; })
      # Editor
      ./vim-rzip.nix
      ./url-open.nix
      ./which-key-nvim.nix
      ./telescope-nvim.nix
      ./gitsigns-nvim.nix
      ./toggleterm-nvim.nix
      ./barbar-nvim.nix
      ./persistence-nvim.nix
      ./todo-comments-nvim.nix
      # Viewer
      ./markview-nvim.nix
      # Coding
      ./mini-nvim.nix
      # Formatting
      (import ./conform-nvim { inherit languages; })
    ]
    ++ (filter pathExists (map (l: ./languages/${l.language}.nix) languages))
  );

  miko.docs = {
    neovim = ''
      # Neovim

      Neovim is a Vim-fork focused on extensibility and agility.

      [Repository](https://github.com/neovim/neovim)

      ## Keybindings

      | Description           | Key           |
      | ---                   | ---           |
      | Increase height by 10 | `<leader>wh+` |
      | Decrease height by 10 | `<leader>wh-` |
      | Increase width by 20  | `<leader>ww+` |
      | Decrease width by 20  | `<leader>ww-` |

      | Description             | Key          |
      | ---                     | ---          |
      | Copy current file path  | `<leader>cf` |
      | Copy relative file path | `<leader>cr` |

      | Description                     | Key          |
      | ---                             | ---          |
      | Toggle diagnostic virtual lines | `<leader>dt` |
    '';
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    plugins = lib.mkBefore [ treesitterPlugins ];

    extraConfig = ''
      set encoding=utf-8
      set nu
      set ruler

      " tab setting
      set expandtab
      set tabstop=2
      set shiftwidth=2
      retab

      " set backspace
      set backspace=indent,eol,start

      " set clipboard
      set clipboard=unnamedplus

      " disable compatibility
      set nocompatible
    '';

    initLua = ''
      -- Clipboard
      if vim.fn.has('wsl') == 1 or os.getenv("SSH_CONNECTION") then
        local function paste()
          return {
            vim.split(vim.fn.getreg(""), '\n'),
            vim.fn.getregtype(""),
          }
        end

        vim.g.clipboard = {
          name = "OSC 52",
          copy = {
            ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
            ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
          },
          paste = {
            ["+"] = paste,
            ["*"] = paste,
          },
        }
      end

      -- Window
      require("which-key").add({
        { "<leader>wh+", "<Cmd>resize +10<CR>", desc = "Increase 10 height" },
        { "<leader>wh-", "<Cmd>resize -10<CR>", desc = "Decrease 10 height" },
        { "<leader>ww+", "<Cmd>vertical resize +20<CR>", desc = "Increase 20 width" },
        { "<leader>ww-", "<Cmd>vertical resize -20<CR>", desc = "Decrease 20 width" },
      })

      -- Copy
      require("which-key").add({
        { "<leader>cf", function() vim.fn.setreg('+', vim.fn.expand('%:p')) end, desc = "Copy current file path" },
        { "<leader>cr", function() vim.fn.setreg('+', vim.fn.expand('%')) end, desc = "Copy relative file path" },
      })

      -- Diagnostics
      vim.diagnostic.config({ virtual_lines = true })

      require("which-key").add({
        {
          "<leader>dt",
          function() vim.diagnostic.config({ virtual_lines = not vim.diagnostic.config().virtual_lines }) end,
          desc = "Toggle diagnostics virtual lines"
        },
      })

      -- Treesitter
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          pcall(vim.treesitter.start, args.buf)
        end,
      })

      -- fold
      vim.o.foldmethod = "expr"
      vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
      vim.o.foldlevel = 99
    '';
  };
}
