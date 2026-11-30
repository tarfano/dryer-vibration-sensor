// GY-521 MPU6050 dryer-sensor case (PLA+)
// Board screws to two posts (M3 x 6 self-tapping). Flat floor for VHB on the dryer top.
// part: "plate" = body + lid side by side, "body", or "lid"
part = "plate";

$fn = 48;

// ---- shared ----
WALL      = 2.39;   // = 6 lines at 0.20 mm layers (use 2.49 for 0.10 mm layers)
FLOOR     = 2.0;
LID_T     = 2.0;
CORNER_R  = 2.0;
LIP_DEPTH = 3.0;
LIP_T     = 1.59;   // = 4 lines at 0.20 mm layers (1.66 for 0.10 mm layers)
FIT       = 0.2;

// ---- MPU6050 (GY-521) ----
MPU_L = 21.0;
MPU_W = 16.0;
MPU_PCB = 1.6;
HOLE_SPACING = 15.5;   // centre to centre
HOLE_EDGE    = 3.0;    // hole centre to the edge WITHOUT the header -- caliper this
POST_H  = 4.0;
POST_D  = 6.0;
PILOT_D = 2.5;         // M3 self-tap into PLA+

IX = MPU_L + 2.0;
IY = MPU_W + 2.0;
IZ = POST_H + MPU_PCB + 2.5 + 14.0 + 4.0;   // posts + pcb + header + Dupont + wire bend
OX = IX + 2*WALL;
OY = IY + 2*WALL;
TOP_Z = FLOOR + IZ;
MX0 = WALL + 1.0;      // board origin; header runs along the +Y edge
MY0 = WALL + 1.0;

module rrect(x, y, h, r) {
    r2 = min(r, x/2 - 0.01, y/2 - 0.01);
    translate([r2, r2, 0]) linear_extrude(h) offset(r = r2) square([x - 2*r2, y - 2*r2]);
}

module body() {
    difference() {
        union() {
            difference() {
                rrect(OX, OY, TOP_Z, CORNER_R);
                translate([WALL, WALL, FLOOR]) rrect(IX, IY, IZ + 1, 0.5);
            }
            for (hx = [MPU_L/2 - HOLE_SPACING/2, MPU_L/2 + HOLE_SPACING/2])
                translate([MX0 + hx, MY0 + HOLE_EDGE, FLOOR - 0.01]) cylinder(d = POST_D, h = POST_H + 0.01);
        }
        // pilot holes (leave 1 mm of floor under each)
        for (hx = [MPU_L/2 - HOLE_SPACING/2, MPU_L/2 + HOLE_SPACING/2])
            translate([MX0 + hx, MY0 + HOLE_EDGE, FLOOR - 1.0]) cylinder(d = PILOT_D, h = POST_H + 1.0);
        // wire notch on the header-side wall, open to the top
        translate([OX/2 - 6, OY - WALL - 1, TOP_Z - 8]) cube([12, WALL + 2, 9]);
    }
}

module lid() {
    LX = IX - 2*FIT;
    LY = IY - 2*FIT;
    difference() {
        union() {
            rrect(OX, OY, LID_T, CORNER_R);
            translate([WALL + FIT, WALL + FIT, LID_T]) difference() {
                rrect(LX, LY, LIP_DEPTH, 0.5);
                translate([LIP_T, LIP_T, -0.5]) rrect(LX - 2*LIP_T, LY - 2*LIP_T, LIP_DEPTH + 1, 0.3);
            }
        }
        translate([OX/2 - 4, -0.01, LID_T - 1]) cube([8, 1.2, 1.01]);
    }
}

if (part == "body") body();
else if (part == "lid") lid();
else { body(); translate([OX + 6, 0, 0]) lid(); }
