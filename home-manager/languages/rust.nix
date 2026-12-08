{
  language,
}:
{
  pkgs,
  ...
}:
{
  miko.docs = {
    rust = ''
      # Rust

      A language empowering everyone to build reliable and efficient software. The compiler is `rustc`.

      [Website](https://www.rust-lang.org/)

      ## Support packages

      - `gcc`: Cargo needs a C toolchain to link the binaries it builds.
    '';

    cargo = ''
      # Cargo

      Cargo downloads your Rust project's dependencies and builds your project.

      [Website](https://doc.rust-lang.org/cargo/)
    '';
  };

  home = {
    packages = with pkgs; [
      gcc
      rustc
      cargo
    ];
  };
}
