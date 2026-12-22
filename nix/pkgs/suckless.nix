# dwm, st, dmenu and slock built from ../../suckless (my patched trees), with the colours of
# suckless/themes/<theme>.h: on NixOS the machine's SUCKLESS_THEME or THEME (prefs/<host>), else
# current.h (a symlink, used by Fedora's `rebuild-suckless <theme>`, which runs make + sudo make install).
{
  pkgs,
  src,
  theme ? "current",
}:
let
  inherit (pkgs) lib stdenv;

  # one tool's tree, with the theme header copied in (config.h includes ../themes/current.h,
  # which is outside the tool's directory)
  toolSrc =
    name:
    pkgs.runCommand "${name}-src" { } ''
      cp -r ${src}/${name} $out
      chmod -R u+w $out
      cp -L ${src}/themes/${theme}.h $out/theme.h
      for f in $out/config.h $out/config.def.h; do
        [ -f "$f" ] && substituteInPlace "$f" --replace-quiet '"../themes/current.h"' '"theme.h"'
      done
      # build output from an in-place Fedora build, if any was committed by accident
      find $out -name '*.o' -delete
    '';

  mk =
    name: extra:
    stdenv.mkDerivation (
      {
        pname = name;
        version = "dotfiles";
        src = toolSrc name;
        nativeBuildInputs = [ pkgs.pkg-config ];
        buildInputs = [
          pkgs.libx11
          pkgs.libxft
          pkgs.libxinerama
          pkgs.libxrandr
          pkgs.libxext
          pkgs.fontconfig
          pkgs.freetype
        ]
        ++ (extra.buildInputs or [ ]);
        # config.mk points at /usr/X11R6 and /usr/include: command-line values win over it
        makeFlags = [
          "CC=${stdenv.cc.targetPrefix}cc"
          "PREFIX=$(out)"
          "X11INC=${pkgs.libx11.dev}/include"
          "X11LIB=${pkgs.libx11}/lib"
          "FREETYPEINC=${pkgs.freetype.dev}/include/freetype2"
        ]
        ++ (extra.makeFlags or [ ]);
        preBuild = "make clean";
        meta.mainProgram = name;
      }
      // removeAttrs extra [
        "buildInputs"
        "makeFlags"
      ]
    );
in
{
  dwm = mk "dwm" {
    # ipc patch (dwm-msg) needs yajl; X11-xcb/xcb-res for the swallow-style pid lookup
    buildInputs = [
      pkgs.yajl
      pkgs.libxcb
    ];
    makeFlags = [ "YAJLINC=${pkgs.yajl}/include/yajl" ];
  };
  st = mk "st" {
    nativeBuildInputs = [
      pkgs.pkg-config
      pkgs.ncurses
    ];
    # `make install` runs tic: put the terminfo into the package instead of ~/.terminfo
    preInstall = ''
      export TERMINFO=$out/share/terminfo
      mkdir -p $TERMINFO
    '';
  };
  dmenu = mk "dmenu" { };
  slock = mk "slock" {
    buildInputs = [ pkgs.libxcrypt ];
    # slock is setuid on NixOS (programs.slock), the Makefile's chmod u+s can't run in the sandbox
    # and NixOS calls the unprivileged group nogroup (Fedora: nobody)
    postPatch = ''
      sed -i '/chmod u+s/d' Makefile
      substituteInPlace config.h --replace-fail 'group = "nobody"' 'group = "nogroup"'
    '';
  };
}
