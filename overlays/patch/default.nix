inputs: final: prev:
with prev;
with prev.vimUtils;
{
  vimPlugins = vimPlugins // {
    sqls-nvim = import ./sqls-nvim.nix prev;
    vim-rzip = import ./vim-rzip.nix prev;
  };

  ntn = import ./ntn.nix prev;
  docker-sbx = import ./docker-sbx.nix prev;
}
