{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.fonts.fontconfig;
in {
  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      inter
      noto-fonts
      noto-fonts-cjk-sans-static
      noto-fonts-color-emoji
    ];

    fonts.fontconfig.defaultFonts = {
      serif = ["Noto Serif" "Noto Serif CJK JP"];
      sansSerif = ["Inter" "Noto Sans" "Noto Sans CJK JP"];
      monospace = ["JetBrainsMono Nerd Font" "Noto Sans Mono"];
      emoji = ["Noto Color Emoji"];
    };
  };
}
