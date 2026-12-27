# Maia: fast, keyboard-first GPU-rendered file manager, from the official Linux release tarball.
{ lib, pkgs, ... }:
let
  pin = lib.importJSON ./version.json;
  inherit (pin) version;
  inherit (pkgs.stdenv.hostPlatform) system;
  arch = lib.head (lib.splitString "-" system);
in
pkgs.stdenv.mkDerivation {
  pname = "maia";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://github.com/yappologistic/Maia/releases/download/v${version}/maia-${version}-linux-${arch}.tar.gz";
    hash = pin.hashes.${system} or (throw "maia: unsupported system ${system}");
  };

  nativeBuildInputs = [ pkgs.autoPatchelfHook ];

  # Maia dlopens Wayland/X11 and GPU backends at runtime.
  runtimeDependencies = with pkgs; [
    libGL
    libglvnd
    libx11
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    vulkan-loader
    wayland
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r bin share $out/
    runHook postInstall
  '';

  meta = {
    description = "Fast, keyboard-first file manager for Linux";
    homepage = "https://github.com/yappologistic/Maia";
    changelog = "https://github.com/yappologistic/Maia/releases/tag/v${version}";
    license = lib.licenses.gpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames pin.hashes;
    mainProgram = "maia";
  };
}
