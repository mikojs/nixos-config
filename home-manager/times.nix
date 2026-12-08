{
  lib,
  pkgs,
  timezones,
  ...
}:
with lib;
optionalAttrs (length timezones > 0) {
  miko.docs = {
    times = ''
      # times

      Show the current time in each configured timezone.

      [Code](https://github.com/mikojs/nixos-config/tree/main/home-manager/times.nix)

      ```sh
      times
      ```
    '';
  };

  home.packages = [
    (pkgs.writeShellApplication {
      name = "times";

      text = ''
        {
          echo "timezone,time"
          ${concatStringsSep "\n" (map (t: ''echo "${t},$(TZ=${t} date +'%Y-%m-%d %H:%M:%S')"'') timezones)}
        } | column -t -s ','
      '';
    })
  ];
}
