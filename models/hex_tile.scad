// Calbench benchmark hex tile
// Stackable (pegs on top, sockets underneath) and tessellating.
// Every feature is a test; see the comments on each module.
//
// Render:  openscad -o tile.stl -D 'name="OVERTURE PETG"' -D 'modifier=""' -D 'colour="BLACK"' \
//                   -D 'info1="MK3S  225C"' -D 'info2="2026-10-22"' hex_tile.scad

name   = "OVERTURE PETG";   // top: brand and type on two lines (split at the last space)
compact = false;            // true: keep a short name (10 characters or less) on one line
modifier = "";             // top, own line above the colour when set ("MATTE")
colour = "BLACK";           // top, last line
info1  = "MK3S  225C";      // underside, line 1 (printer, nozzle temp)
info2  = "2026-10-22";      // underside, line 2 (date)
font   = "DejaVu Sans Condensed:style=Bold";  // condensed: more letters fit at a printable size

F   = 50;          // across flats
H   = 8;           // height without pegs
R   = F / sqrt(3); // centre to vertex
clr = 0.2;         // peg-to-socket clearance per side: the stacking fit test

peg_d = 4.5;  peg_h = 2.0;  peg_r = 19.5;      // pegs at the three 0/120/240° vertices
sock_d = peg_d + 2 * clr;  sock_h = peg_h + 0.4;

tun_w = 11;  tun_z0 = 1.4;  tun_z1 = 4.6;        // bridge test: 11 mm span through the tile
panel_w = 33; panel_y = 0; recess = 1.0; text_up = 0.8;
under = 2.5;  // height of the 45° and 60° undercuts
under70 = 2.0; // the 70° one is shorter so it stays clear of the socket near it
edge = 0.8;   // decorative chamfer round the top edge

// Wall mounting: two magnets either side of the tunnel, mirrored so the tile hangs
// balanced on a steel sheet. Pockets are closed on top (glue on sides and back).
mag_d = 6;  mag_h = 3;  mag_clr = 0.15;  // 6x3 mm magnets; clearance per side for glue
mag_x = 12;                              // centre distance from the tile centre

$fn = 48;

module hex(h) cylinder(r = R, h = h, $fn = 6);

// Overhang test: the bottom edge of a side face is cut back so the wall above it
// overhangs at `ang` degrees from vertical. Three faces: 45°, 60°, 70°.
module undercut(face_ang, ang, under = under) {
  d = under * tan(ang);
  rotate([0, 0, face_ang]) rotate([90, 0, 0])
    linear_extrude(height = 2 * R, center = true)
      polygon([[F/2 - d, -0.01], [F/2 + 1, -0.01], [F/2 + 1, under], [F/2, under]]);
}

// Text sizing. OpenSCAD 2021 can't measure text, so these were measured once for
// DejaVu Sans Condensed Bold: capitals are 1.03 x the size tall (counting the overshoot
// on O, G, S), and each character's advance width, per unit of size, is in the table
// (I is 0.45, W is 1.35). A line's width is the sum over its characters.
CAP = 1.03;
function sum(v, i = 0) = i >= len(v) ? 0 : v[i] + sum(v, i + 1);
GLYPHS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-+_.#/&()° ";
GLYPH_W = [0.944, 0.93, 0.895, 1.013, 0.834, 0.834, 1.001, 1.021, 0.454, 0.454, 0.946, 0.778, 1.215, 1.021, 1.037, 0.894, 1.037, 0.94, 0.824, 0.86, 0.991, 0.944, 1.346, 0.941, 0.883, 0.885, 0.849, 0.849, 0.849, 0.849, 0.849, 0.849, 0.849, 0.849, 0.849, 0.849, 0.507, 1.023, 0.61, 0.464, 1.023, 0.446, 1.064, 0.558, 0.558, 0.61, 0.425];
function glyph_w(c) = let(k = search(c, GLYPHS)) len(k) ? GLYPH_W[k[0]] : 1.05;  // unknown: assume wide
function text_w(t) = sum([for (c = t) glyph_w(c)]);
// Size for one line: capital height at most h, width at most w.
function cap_size(t, w, h) = min(h / CAP, w / max(0.5, text_w(t)));
// Placed by baseline and shifted down by half the capital height, so the capitals are centred
// on the point. (valign = "center" centres the font's whole line box, which leaves room for
// accents and descenders, so capitals would sit high.)
module label(t, sz) translate([0, -CAP * sz / 2]) text(t, size = sz, font = font, halign = "center", valign = "baseline");

// Split "OVERTURE PETG" -> ["OVERTURE", "PETG"] at the last space. With compact on, a
// short name like "ESUN PLA" stays on one line, saving a line of text.
function last_space(t, i) = i < 0 ? -1 : t[i] == " " ? i : last_space(t, i - 1);
function substr(t, a, b) = a >= b ? "" : str(t[a], substr(t, a + 1, b));
function name_lines(t) = let(k = last_space(t, len(t) - 1))
  ((compact && len(t) <= 10) || k < 1) ? [t] : [substr(t, 0, k), substr(t, k + 1, len(t))];

// Text lines: name (one or two), then modifier and colour, each on its own line.
lines = concat(name_lines(name), [for (t = [modifier, colour]) if (t != "") t]);
n = len(lines);
// Four lines need a slightly taller panel (19 -> 22 mm). It grows toward the flats,
// which are 14 mm away; the pegs' closest point is to the side, so that wall is unchanged.
panel_h = n >= 4 ? 22 : 19;
margin  = 1.0;   // clear floor between the text and the panel's edges
gap     = 1.2;   // between lines
// Wanted capital heights: name lines larger than the modifier/colour lines. A line too long
// for the width comes out smaller; then the whole block is scaled down, if needed, so it
// fits the panel height with the margin.
nname   = len(name_lines(name));
want    = [for (i = [0 : n - 1]) cap_size(lines[i], panel_w - 3, i < nname ? 6.0 : 4.6)];
fit     = min(1, (panel_h - 2 * margin - (n - 1) * gap) / (CAP * sum(want)));
sizes   = [for (x = want) x * fit];
block   = CAP * sum(sizes) + (n - 1) * gap;
// centre of line i: from the top of the block down
function line_y(i) = block / 2 - (i > 0 ? CAP * sum([for (j = [0 : i - 1]) sizes[j]]) : 0) - i * gap - CAP * sizes[i] / 2;

module tile() {
  difference() {
    hex(H);
    // decorative top-edge chamfer
    translate([0, 0, H - edge]) difference() {
      cylinder(r = R + 1, h = edge + 0.01, $fn = 6);
      cylinder(r1 = R, r2 = R - edge * 2 / sqrt(3), h = edge + 0.02, $fn = 6);
    }
    // bridge: tunnel straight through two opposite faces
    translate([-tun_w/2, -R - 1, tun_z0]) cube([tun_w, 2 * R + 2, tun_z1 - tun_z0]);
    // overhangs
    undercut(30, 45);  undercut(150, 60);  undercut(330, 70, under70);
    // sockets underneath (fit test against the next tile's pegs)
    for (a = [0, 120, 240]) rotate([0, 0, a]) translate([peg_r, 0, -0.01]) cylinder(d = sock_d, h = sock_h);
    // recessed text panel on top
    translate([-panel_w/2, panel_y - panel_h/2, H - recess]) cube([panel_w, panel_h, recess + 0.01]);
    // magnet pockets
    for (sx = [-1, 1]) translate([sx * mag_x, 0, -0.01]) cylinder(d = mag_d + 2 * mag_clr, h = mag_h + 0.2);
    // engraved underside text, mirrored so it reads correctly from below
    translate([0, 0, -0.01]) linear_extrude(0.6) mirror([1, 0, 0]) {
      translate([0, 8.5]) label(info1, cap_size(info1, 24, 3.4));
      translate([0, -8.5]) label(info2, cap_size(info2, 20, 3.0));
    }
  }
  // raised text inside the recess: small detail + retraction between letters
  translate([0, panel_y, H - recess]) linear_extrude(text_up)
    for (i = [0 : n - 1])
      translate([0, line_y(i)]) label(lines[i], sizes[i]);
  // pegs: cylinders (curved walls) and, three far-apart islands per layer = stringing test
  for (a = [0, 120, 240]) rotate([0, 0, a]) translate([peg_r, 0, H - 0.01])
    cylinder(d1 = peg_d, d2 = peg_d - 0.6, h = peg_h);
}

tile();
