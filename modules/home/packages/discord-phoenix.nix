{
  lib,
  fetchurl,
  runCommand,
  brotli,
  makeWrapper,
  makeDesktopItem,
  gst_all_1,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  glib,
  libgbm,
  libglvnd,
  libpulseaudio,
  libva,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  nspr,
  nss,
  pango,
  pipewire,
  stdenv,
  udev,
  vulkan-loader,
  wayland,
}: let
  version = "2.0.100825";
  src = fetchurl {
    url = "https://development.dl2.discordapp.net/distro/phoenix/development/linux/x64/${version}/full.distro";
    sha256 = "0d7c2f8b1e672ef96e0ed293e3a52b7ff204bc97ee136a5787fdfe57bdda5402";
  };

  gst = with gst_all_1; [gstreamer gst-plugins-base gst-plugins-good gst-plugins-bad gst-libav];

  libs =
    [
      alsa-lib
      at-spi2-atk
      at-spi2-core
      cairo
      cups
      dbus
      expat
      fontconfig
      glib
      libgbm
      libglvnd
      libpulseaudio
      libva
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxkbcommon
      libxrandr
      nspr
      nss
      pango
      pipewire
      stdenv.cc.cc.lib
      udev
      vulkan-loader
      wayland
    ]
    ++ gst;

  desktopItem = makeDesktopItem {
    name = "discord-phoenix";
    desktopName = "Discord Phoenix";
    exec = "discord-phoenix %u";
    icon = "com.discord.libdiscord";
    startupWMClass = "com.discord.libdiscord";
    categories = ["Network" "InstantMessaging"];
  };
in
  runCommand "discord-phoenix-${version}" {
    nativeBuildInputs = [brotli makeWrapper];
    meta.mainProgram = "discord-phoenix";
  } ''
    mkdir -p $out/opt $out/bin
    brotli -dc ${src} | tar -x -C $out/opt --strip-components=1 files
    ln -s ${desktopItem}/share $out/share
    makeWrapper $out/opt/bin/discord-phoenix $out/bin/discord-phoenix \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath libs}:/run/opengl-driver/lib \
      --set GST_PLUGIN_SYSTEM_PATH_1_0 ${lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" gst}
  ''
