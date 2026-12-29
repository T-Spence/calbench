// Calbench fan tower (step 8, pass 1): one block per fan setting.
// Each block has a 60° overhang (left), a 70° overhang (right) and a bridge across the
// middle. Calbench changes the overhang/bridge fan per block in the G-code.
// Notches on the front of the left pillar count the block: 1 notch = bottom block.

blocks = 5;     // number of fan settings
bh     = 8;     // block height
base   = 1;     // solid base plate under block 1

pw   = 10;      // pillar width (X): room for up to 6 notches
gap  = 24;      // bridge span
d    = 12;      // depth (Y)
slab = 1.2;     // bridge thickness (6 layers at 0.2 mm)
wz   = 2;       // overhang wedges start this far above each block's floor
wh   = 4;       // and rise this much

W = 2 * pw + gap;

// A wedge growing out of a vertical face: its underside overhangs at `ang` from vertical.
module wedge(ang, dir) {
  p = wh * tan(ang);
  rotate([90, 0, 0]) linear_extrude(height = d) polygon(dir > 0
    ? [[0, 0], [p, wh], [0, wh]]
    : [[0, 0], [0, wh], [-p, wh]]);
}

module block(i) {
  z = base + i * bh;
  difference() {
    union() {
      translate([0, 0, z]) cube([pw, d, bh]);                       // left pillar
      translate([pw + gap, 0, z]) cube([pw, d, bh]);                // right pillar
      translate([0, 0, z + bh - slab]) cube([W, d, slab]);          // bridge
      translate([0, d, z + wz]) wedge(60, -1);                      // 60° on the left face
      translate([W, d, z + wz]) wedge(70, 1);                       // 70° on the right face
    }
    // block number: notches up the front of the left pillar
    for (n = [0 : i]) translate([1 + n * 1.6, -0.01, z + 0.8]) cube([0.8, 0.8, bh - slab - 1.6]);
  }
}

translate([-W / 2, -d / 2, 0]) {
  translate([-12, -4, 0]) cube([W + 24 + 4, d + 8, base]);           // base plate, wider for grip
  for (i = [0 : blocks - 1]) block(i);
}
