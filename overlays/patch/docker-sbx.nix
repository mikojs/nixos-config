# FIXME: versionCheckPhase runs the binary inside Sbx.app, after which macOS
# App Management protects the bundle and Nix fails to clear its flags while
# registering the output ("clearing flags of path ... Operation not
# permitted"). Same class of failure as https://github.com/NixOS/nix/pull/16626.
{
  docker-sbx,
  stdenvNoCC,
  ...
}:
docker-sbx.overrideAttrs {
  doInstallCheck = !stdenvNoCC.hostPlatform.isDarwin;
}
