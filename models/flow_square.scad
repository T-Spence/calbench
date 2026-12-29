// Calbench swatch: flow fine-tune squares (pass 2 of the flow step) and the optional
// ironing and fuzzy-skin swatches.
// One square per flow value; the number of notches on the front face identifies it
// (1 notch = lowest flow, counting up). Judge the TOP surface: no gaps, no ridges.
idx  = 1;     // 1..9
size = 25;
h    = 2.6;   // 13 layers at 0.2 mm: solid all the way, several top layers to judge
ox   = 0;     // position on the bed (front-left corner), set by calbench
oy   = 0;
nw   = 1.2;   // notch width and depth: fuzzy-skin swatches use deeper ones so the
nd   = 0.8;   // texture can't blur the count

translate([ox, oy, 0]) difference() {
  cube([size, size, h]);
  for (i = [0 : idx - 1])
    translate([2.5 + i * 2.6, -0.01, -0.01]) cube([nw, nd, h + 0.02]);
}
