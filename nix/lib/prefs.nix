# Reads a prefs/<hostname> file (KEY=value lines, # comments, see prefs/default) into an attrset.
# Empty values are left out, so `prefs.FONT_SIZE or "14"` falls back. THEME defaults to meadow.
file:
let
  lines = builtins.filter builtins.isString (builtins.split "\n" (builtins.readFile file));
  parse = builtins.match "[[:space:]]*([A-Z_]+)[[:space:]]*=[[:space:]]*([^#[:space:]]*).*";
  pairs = builtins.filter (m: m != null && builtins.elemAt m 1 != "") (map parse lines);
in
{
  THEME = "meadow";
}
// builtins.listToAttrs (
  map (m: {
    name = builtins.elemAt m 0;
    value = builtins.elemAt m 1;
  }) pairs
)
