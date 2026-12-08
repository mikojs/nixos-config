{
  pkgs,
  ...
}:
{
  miko.docs = {
    "neovim/onenord-nvim" = ''
      # Neovim onenord.nvim

      Onenord.nvim is a colorscheme plugin for Neovim.

      [Repository](https://github.com/rmehri01/onenord.nvim)
    '';
  };

  programs.neovim.plugins = with pkgs.vimPlugins; [
    {
      plugin = onenord-nvim;
      type = "lua";
      config = ''
        require('onenord').setup()
      '';
    }
  ];
}
