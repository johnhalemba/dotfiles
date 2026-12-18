# A Plymouth theme from ../../plymouth/<theme> (dusk or melange): the PNGs plus <theme>.plymouth,
# with ImageDir pointed at the store instead of /usr/share/plymouth/themes/<theme>.
{
  stdenvNoCC,
  theme,
  src,
}:
stdenvNoCC.mkDerivation {
  pname = "plymouth-theme-${theme}";
  version = "dotfiles";
  inherit src;
  installPhase = ''
    dir=$out/share/plymouth/themes/${theme}
    install -Dm644 -t $dir *.png ${theme}.plymouth
    substituteInPlace $dir/${theme}.plymouth \
      --replace-fail "/usr/share/plymouth/themes/${theme}" "$dir"
  '';
}
