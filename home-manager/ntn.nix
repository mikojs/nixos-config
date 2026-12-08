{
  pkgs,
  ...
}:
{
  miko.docs = {
    ntn = ''
      # Notion CLI

      Official Notion CLI, authenticated via `ntn login` (OAuth, credentials stored in the system keychain).

      [Website](https://developers.notion.com/cli/get-started/overview)
    '';
  };

  home = {
    packages = [
      pkgs.ntn
    ];
  };
}
