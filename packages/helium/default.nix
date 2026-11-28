# Based on https://github.com/nix-community/nur-combined/blob/main/repos/Ev357/pkgs/helium/default.nix
{
  lib,
  pkgs,
  ...
}:
# Update with ./update.fish.
let
  pin = lib.importJSON ./version.json;
  inherit (pin) version;
  inherit (pkgs.stdenv.hostPlatform) system;
  arch =
    {
      x86_64-linux = "x86_64";
      aarch64-linux = "arm64";
    }
    .${system} or (throw "helium: unsupported system ${system}");
in
pkgs.appimageTools.wrapType2 rec {
  pname = "helium";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://github.com/imputnet/helium-linux/releases/download/${version}/helium-${version}-${arch}.AppImage";
    hash = pin.hashes.${system};
  };

  extraInstallCommands =
    let
      contents = pkgs.appimageTools.extract { inherit pname version src; };
    in
    ''
      mkdir -p "$out/share/applications"
      mkdir -p "$out/share/lib/helium"
      cp -r ${contents}/opt/helium/locales "$out/share/lib/helium"
      cp -r ${contents}/usr/share/* "$out/share"
      cp "${contents}/${pname}.desktop" "$out/share/applications/"
    '';

  meta = {
    description = "Private, fast, and honest web browser based on Chromium";
    homepage = "https://github.com/imputnet/helium-chromium";
    changelog = "https://github.com/imputnet/helium-linux/releases/tag/${version}";
    platforms = builtins.attrNames pin.hashes;
    license = lib.licenses.gpl3;
    mainProgram = "helium";
  };
}
