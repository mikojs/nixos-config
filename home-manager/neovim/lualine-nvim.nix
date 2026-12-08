{
  pkgs,
  ...
}:
{
  miko.docs = {
    "neovim/lualine-nvim" = ''
      # Neovim lualine.nvim

      Lualine.nvim is a statusline plugin for Neovim.

      [Repository](https://github.com/nvim-lualine/lualine.nvim)
    '';
  };

  programs.neovim.plugins = with pkgs.vimPlugins; [
    {
      plugin = lualine-nvim;
      type = "lua";
      config = ''
        require("lualine").setup({
          options = {
             theme = "onenord",
          },
        })
      '';
    }
  ];
}
