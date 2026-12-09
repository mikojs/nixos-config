# FIXME: versionCheckHook runs sbx from inside Sbx.app, after which macOS refuses the
# daemon's lchflags on the bundle ("clearing flags of path ... Operation not
# permitted"). Same failure as https://github.com/NixOS/nixpkgs/pull/554105.
{
  docker-sbx,
  stdenv,
  ...
}:
docker-sbx.overrideAttrs (old: {
  doInstallCheck = old.doInstallCheck && !stdenv.hostPlatform.isDarwin;
})
