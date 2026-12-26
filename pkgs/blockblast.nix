{
  lib,
  pkgs,
  stdenv,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  python3,
  grim,
  libimobiledevice,
  libusbmuxd,
  src,
}: let
  ui = import "${src}/ui" {inherit pkgs;};
  python = python3.withPackages (p: [p.numpy p.scipy]);
in
  stdenv.mkDerivation {
    pname = "blockblast";
    version = "0-unstable-2026-12-26";

    inherit src;

    nativeBuildInputs = [makeWrapper copyDesktopItems];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild
      $CC -O3 -shared -fPIC -pthread solver.c -o solver.so
      runHook postBuild
    '';

    # blockblast.py uses the solver.so and blockblast-ui beside it instead of building them.
    # mirror-ipad comes from the system PATH: dotnix's ipad-mirror module installs it.
    installPhase = ''
      runHook preInstall
      install -Dm644 -t $out/share/blockblast blockblast.py qvh_frames.py jungle-buttons.npz solver.so
      ln -s ${lib.getExe' ui "blockblast-ui"} $out/share/blockblast/
      makeWrapper ${lib.getExe python} $out/bin/blockblast \
        --add-flags $out/share/blockblast/blockblast.py \
        --prefix PATH : ${lib.makeBinPath [grim libimobiledevice libusbmuxd]}
      runHook postInstall
    '';

    desktopItems = [
      (makeDesktopItem {
        name = "blockblast-helper"; # matches the window's app_id
        desktopName = "Block Blast helper";
        exec = "blockblast";
        icon = "applications-games";
        categories = ["Game"];
      })
    ];

    meta = {
      description = "Block Blast solver and iPad autoplay helper";
      mainProgram = "blockblast";
      platforms = lib.platforms.linux;
    };
  }
