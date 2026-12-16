{
  pkgs,
  lib,
  inputs,
  system,
  mkTapeToml,
  ...
}: let
  qmlPrefix = pkgs.qt6.qtbase.qtQmlPrefix;
  pluginPrefix = pkgs.qt6.qtbase.qtPluginPrefix;

  m3shapes = inputs.m3shapes.packages.${system}.default;

  tapeToml = mkTapeToml ./tape.toml {
    insert = [
      "hyprctl reload"
      "pkill -x 'qs|quickshell|[.]quickshell-wra' || true"
      "qs -c nebula -d"
    ];
    eject = [
      "hyprctl reload"
      "pkill -x 'qs|quickshell|[.]quickshell-wra' || true"
    ];
  };

  qtModules = [
    pkgs.qt6.qtmultimedia
    pkgs.qt6.qtimageformats
  ];

  qmlDirs =
    ["${m3shapes}/${qmlPrefix}"]
    ++ map (p: "${p}/${qmlPrefix}") qtModules;
  pluginDirs = map (p: "${p}/${pluginPrefix}") qtModules;

  tape = pkgs.runCommand "featured-tape-nebula" {} ''
    mkdir -p "$out"
    for item in hypr quickshell matugen ghostty; do
      if [ -e "${inputs.nebula-dots}/$item" ]; then
        cp -r "${inputs.nebula-dots}/$item" "$out/$item"
      fi
    done
    chmod -R u+w "$out"

    if [ -f "$out/hypr/hyprland/execs.lua" ]; then
      sed -i \
        -e "s#/usr/lib/mate-polkit/polkit-mate-authentication-agent-1#${pkgs.mate-polkit}/libexec/polkit-mate-authentication-agent-1#g" \
        "$out/hypr/hyprland/execs.lua"
    fi

    cp ${tapeToml} "$out/tape.toml"
  '';
in {
  name = "nebula";
  inherit tape qmlDirs pluginDirs;
  needsQuickshell = true;

  packages =
    qtModules
    ++ [m3shapes]
    ++ (with pkgs; [
      matugen
      wl-clipboard
      cliphist
      fuzzel
      hypridle
      hyprlock
      brightnessctl
      wireplumber
      pipewire
      playerctl
      grim
      slurp
      jq
      cava
      gpu-screen-recorder
      ffmpeg
      zenity
      libnotify
      networkmanager
      pciutils
      xdg-utils
      dbus
      mate-polkit
      material-symbols
      inter
      nerd-fonts.symbols-only
      papirus-icon-theme
      qt6.qtdeclarative
      qt6.qtshadertools
    ]);

  apps = with pkgs; [
    ghostty
    fastfetch
  ];

  env = {
    NIXPKGS_QT6_QML_IMPORT_PATH = lib.concatStringsSep ":" qmlDirs;
    QML2_IMPORT_PATH = lib.concatStringsSep ":" qmlDirs;
    QT_PLUGIN_PATH = lib.concatStringsSep ":" pluginDirs;
  };
}
