{ pkgs }:

pkgs.runCommand "waycat-font" { } ''
  install -Dm644 ${../waybar/scripts/fonts/Waycat.ttf} $out/share/fonts/truetype/Waycat.ttf
''