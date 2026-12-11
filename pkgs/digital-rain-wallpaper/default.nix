{
  lib,
  runCommand,
  python3,
  ffmpeg,

  # base16 palette used to tint the scene (defaults to kanagawa).
  # not named `palette`: callPackage would fill that from nixpkgs
  base16Palette ? {
    base00 = "#1f1f28";
    base01 = "#16161d";
    base02 = "#223249";
    base03 = "#54546d";
    base04 = "#727169";
    base05 = "#dcd7ba";
    base06 = "#c8c093";
    base07 = "#717c7c";
    base08 = "#c34043";
    base09 = "#ffa066";
    base0A = "#c0a36e";
    base0B = "#76946a";
    base0C = "#6a9589";
    base0D = "#7e9cd8";
    base0E = "#957fb8";
    base0F = "#d27e99";
  },
  width ? 1920,
  height ? 1080,
  # GHOST_MUTATE in render.py must divide `frames`
  frames ? 360,
  fps ? 24,
  # pixel art: each art pixel becomes a pixelScale x pixelScale block
  pixelScale ? 3,
  colors ? 64,
}:

let
  python = python3.withPackages (ps: with ps; [
    pillow
    numpy
  ]);
in
runCommand "digital-rain-wallpaper.gif"
  {
    nativeBuildInputs = [
      python
      ffmpeg
    ];
    meta = {
      description = "Seamlessly looping pixel art digital rain, tinted by a base16 palette";
      license = lib.licenses.mit;
    };
  }
  ''
    mkdir -p $out frames
    python3 ${./render.py} \
      --width ${toString width} \
      --height ${toString height} \
      --frames ${toString frames} \
      --pixel-scale ${toString pixelScale} \
      --colors ${toString colors} \
      --out frames \
      --palette ${lib.escapeShellArg (builtins.toJSON base16Palette)}

    # two pass GIF: the frames already share one flat palette, so collect it
    # across the whole loop and map with no dithering at all -- dithering would
    # break the flat pixel blocks apart
    ffmpeg -v error -framerate ${toString fps} -i frames/frame%04d.png \
      -vf "palettegen=max_colors=${toString colors}:stats_mode=full" gifpalette.png
    ffmpeg -v error -framerate ${toString fps} -i frames/frame%04d.png -i gifpalette.png \
      -lavfi "paletteuse=dither=none:diff_mode=rectangle" \
      -loop 0 $out/rain.gif
  ''
