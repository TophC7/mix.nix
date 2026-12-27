# TExplorer: GPU-accelerated Rust/GPUI file explorer, from the official Linux release tarball.
{ lib, pkgs, ... }:
let
  pin = lib.importJSON ./version.json;
  inherit (pin) version;
in
pkgs.stdenv.mkDerivation {
  pname = "texplorer";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://github.com/Textic/TExplorer/releases/download/v${version}/texplorer-v${version}-linux-x86_64.tar.gz";
    inherit (pin) hash;
  };

  nativeBuildInputs = [ pkgs.autoPatchelfHook ];

  buildInputs = with pkgs; [
    freetype
    libgcc
    libxcb
    libxkbcommon
    openssl
  ];

  # GPUI dlopens its GPU and Wayland backends at runtime.
  runtimeDependencies = with pkgs; [
    fontconfig
    libGL
    vulkan-loader
    wayland
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 texplorer $out/bin/texplorer
    install -Dm644 texplorer.desktop $out/share/applications/texplorer.desktop
    install -Dm644 texplorer.png $out/share/icons/hicolor/256x256/apps/texplorer.png
    install -Dm644 texplorer.svg $out/share/icons/hicolor/scalable/apps/texplorer.svg
    runHook postInstall
  '';

  meta = {
    description = "Fast GPU-accelerated file explorer built with Rust and GPUI";
    homepage = "https://github.com/Textic/TExplorer";
    changelog = "https://github.com/Textic/TExplorer/releases/tag/v${version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "texplorer";
  };
}
