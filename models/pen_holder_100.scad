// ============================================================
// 100-Pen Display / Riser (bleacher-style, tiered)
// Parametric OpenSCAD model based on the "64-Pen Display"
// design pattern (8 rows x 8 holes, 10mm dia x 18mm deep holes),
// scaled up to a 10 rows x 10 holes grid = 100 pens.
//
// Each row sits on its own raised step so every row of pens is
// visible from the front, like stadium seating. Prints flat on
// the build plate with no supports needed.
//
// Open in OpenSCAD (https://openscad.org): F5 to preview, F6 to
// render, then File > Export > Export as STL.
//
// Command line (no GUI needed):
//   openscad -o pen_holder_100.stl pen_holder_100.scad
// ============================================================

/* [Grid] */
cols        = 10;      // holes per row (left-right)
rows        = 10;      // number of rows / steps (front-to-back)  -> rows*cols = 100 pens

/* [Pen holes] */
hole_dia    = 10;      // pen hole diameter (mm)
hole_depth  = 18;      // pen hole depth (mm), drilled down from each step's top surface
chamfer     = 1;       // small lead-in chamfer at the top of each hole, for easy insertion (mm)

/* [Steps] */
pitch_x     = 16;      // hole spacing across a row (mm)
step_depth  = 16;      // front-to-back depth of each step/tread (mm)
step_height = 8;       // rise of each step (mm)
base        = 12;      // base slab thickness under the lowest (front) step (mm)
side_wall   = 6;       // material left/right of the outermost holes (mm)

/* [Render quality] */
$fn = 32;               // circle smoothness (raise to 48-64 for a final high-quality render)

// -------------------------------------------------------------
// Derived dimensions
// -------------------------------------------------------------
width       = (cols - 1) * pitch_x + hole_dia + 2 * side_wall;
depth       = rows * step_depth;
total_height = base + rows * step_height;

// sanity check: make sure even the front-most (shortest) step has
// enough material for the hole depth plus a safety margin
front_step_material = base + step_height;
min_margin = front_step_material - hole_depth;
echo(str("Footprint: ", width, "mm x ", depth, "mm, height: ", total_height, "mm, pens: ", rows*cols));
echo(str("Front step material under hole: ", front_step_material, "mm (margin ", min_margin, "mm)"));

// -------------------------------------------------------------
// Solid staircase body: union of stacked slabs, each one step
// shorter (in y) and one step taller (in z) than the last, which
// reconstructs a stair/bleacher profile extruded across width.
// -------------------------------------------------------------
module stair_body() {
    for (r = [1 : rows]) {
        y0 = (r - 1) * step_depth;
        h  = base + r * step_height;
        translate([-width / 2, y0, 0])
            cube([width, depth - y0, h]);
    }
}

// -------------------------------------------------------------
// One pen hole with a small chamfer at the opening
// -------------------------------------------------------------
module pen_hole(top_z) {
    translate([0, 0, top_z - hole_depth])
        cylinder(h = hole_depth + 1, d = hole_dia);

    if (chamfer > 0) {
        translate([0, 0, top_z - chamfer])
            cylinder(h = chamfer + 0.5, d1 = hole_dia, d2 = hole_dia + 2 * chamfer);
    }
}

// -------------------------------------------------------------
// Main assembly
// -------------------------------------------------------------
module pen_holder() {
    difference() {
        stair_body();

        for (r = [1 : rows]) {
            tread_top = base + r * step_height;
            tread_y   = (r - 1) * step_depth + step_depth / 2;
            for (c = [0 : cols - 1]) {
                x = -width / 2 + side_wall + hole_dia / 2 + c * pitch_x;
                translate([x, tread_y, 0])
                    pen_hole(tread_top);
            }
        }
    }
}

pen_holder();
