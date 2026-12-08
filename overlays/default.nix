{
  inputs,
  ...
}:
{
  nixpkgs.overlays = [
    (import ./patch inputs)
  ];
}
