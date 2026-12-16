{
  pkgs,
  lib,
  inputs,
  mkTapeToml,
  ...
}: let
  tapeToml = mkTapeToml ./tape.toml {
    insert = [
      "mmsg -s -d reload_config || hyprctl reload"
      "pkill -x 'qs|quickshell|[.]quickshell-wra|noctalia' || true"
      "noctalia -d"
    ];
    eject = [
      "pkill -x noctalia || true"
    ];
  };
  tape = pkgs.runCommand "featured-tape-noctalia-libre" {} ''
    mkdir -p "$out"
    for item in btop foot helix hypr mango noctalia; do
      if [ -e "${inputs.noctalia-libre-dots}/$item" ]; then
        cp -r "${inputs.noctalia-libre-dots}/$item" "$out/$item"
      fi
    done

    cp ${tapeToml} "$out/tape.toml"
  '';
in {
  name = "noctalia-libre";
  inherit tape;

  packages = with pkgs; [
    (pkgs.noctalia or pkgs.noctalia-shell)
    mangowc
    cliphist
    pamixer
    hyprshot
    swayosd
    bibata-cursors
    wl-clipboard
    hyprpicker
    maple-mono.NF
    monocraft
  ];

  apps = with pkgs; [
    foot
    btop
    helix
  ];

  env = {};
}
