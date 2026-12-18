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
  version = "2.0.101991";
  src = fetchurl {
    url = "https://development.dl2.discordapp.net/distro/phoenix/development/linux/x64/${version}/full.distro";
    sha256 = "sha256-n2HrJ7Zlss2yLXfChvYgQcGmA6N7Z4Vl5R6djZXx4UE=";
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
      --set GST_PLUGIN_SYSTEM_PATH_1_0 ${lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" gst} \
      --set-default GST_VA_ALL_DRIVERS 1
  ''
