// Calbench bridge swatch (step 8, pass 2): two pillars joined by a 25 mm bridge.
// One swatch per bridge speed or flow; notches on the front of the left pillar
// identify it (1 notch = lowest value).
idx  = 1;
ox   = 0;    // bed position (front-left corner of the swatch), set by calbench
oy   = 0;
pw   = 10;   // pillar width: room for up to 6 notches
gap  = 25;   // bridge span
d    = 12;   // depth
ph   = 3;    // clearance under the bridge: enough to see sag, short to print
slab = 1.2;  // bridge thickness

translate([ox, oy, 0]) difference() {
  union() {
    cube([pw, d, ph + slab]);
    translate([pw + gap, 0, 0]) cube([pw, d, ph + slab]);
    translate([0, 0, ph]) cube([2 * pw + gap, d, slab]);
  }
  for (n = [0 : idx - 1]) translate([1 + n * 1.6, -0.01, 0.6]) cube([0.8, 0.8, ph + 0.6]);
}
