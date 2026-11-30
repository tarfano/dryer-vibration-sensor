// XIAO ESP32C3 dryer-sensor case (PLA+)
// Antenna (40 x 20 mm FPC) tapes to the underside of the lid.
// XIAO sits pins-down on two wall-to-wall ledges; Dupont wires exit the far-end notch.
// part: "plate" = body + lid side by side, "body", or "lid"
part = "plate";

$fn = 48;

// ---- shared ----
WALL      = 2.39;   // = 6 lines at 0.20 mm layers (use 2.49 for 0.10 mm layers)
FLOOR     = 2.0;
LID_T     = 2.0;
CORNER_R  = 2.0;
LIP_DEPTH = 3.0;    // lid skirt depth
LIP_T     = 1.59;   // = 4 lines at 0.20 mm layers (1.66 for 0.10 mm layers)
FIT       = 0.2;    // skirt clearance per side

// ---- XIAO ----
XIAO_L = 21.0;
XIAO_W = 17.8;
PCB    = 1.0;
DUPONT_STACK = 2.5 + 14.0;   // header plastic + female Dupont housing
BEND   = 6.0;                // room for wires to turn
IX = 46.0;                   // interior, sized for the antenna on the lid
IY = 26.0;

BOARD_Z = FLOOR + DUPONT_STACK + BEND;      // underside of the XIAO
IZ      = BOARD_Z + PCB + 3.5 + 3.0 - FLOOR;
OX = IX + 2*WALL;
OY = IY + 2*WALL;
TOP_Z = FLOOR + IZ;

BX0 = WALL + 0.4;                 // board edge at USB-end wall
BY0 = OY/2 - XIAO_W/2;
IY0 = WALL;  IY1 = OY - WALL;
GUIDE_GAP = 0.3;
G_LO = BY0 - GUIDE_GAP;
G_HI = BY0 + XIAO_W + GUIDE_GAP;
FX0  = BX0 + XIAO_L - 1.2;        // far-end support start (1.2 mm ledge under board)
FB_T = 4.2;                       // far-end support thickness
USB_CZ = BOARD_Z + PCB + 1.6;     // USB-C connector centre height

module rrect(x, y, h, r) {
    r2 = min(r, x/2 - 0.01, y/2 - 0.01);
    translate([r2, r2, 0]) linear_extrude(h) offset(r = r2) square([x - 2*r2, y - 2*r2]);
}

module body() {
    difference() {
        union() {
            // shell
            difference() {
                rrect(OX, OY, TOP_Z, CORNER_R);
                translate([WALL, WALL, FLOOR]) rrect(IX, IY, IZ + 1, 0.5);
            }
            // USB end: thickened end wall = ledge under board end
            translate([WALL - 0.01, IY0, FLOOR - 0.01]) cube([BX0 + 1.5 - WALL, IY1 - IY0, BOARD_Z - FLOOR]);
            // USB end side guides
            translate([WALL - 0.01, IY0,  BOARD_Z - 0.01]) cube([BX0 + 1.5 - WALL, G_LO - IY0, 2]);
            translate([WALL - 0.01, G_HI, BOARD_Z - 0.01]) cube([BX0 + 1.5 - WALL, IY1 - G_HI, 2]);
            // far end: wall-to-wall support
            translate([FX0, IY0, FLOOR - 0.01]) cube([FB_T, IY1 - IY0, BOARD_Z - FLOOR]);
            // far end: board stop
            translate([BX0 + XIAO_L + 0.3, IY0, BOARD_Z - 0.01]) cube([FB_T - 1.2 - 0.3, IY1 - IY0, 2.5]);
            // far end side guides
            translate([FX0, IY0,  BOARD_Z - 0.01]) cube([1.5, G_LO - IY0, 2]);
            translate([FX0, G_HI, BOARD_Z - 0.01]) cube([1.5, IY1 - G_HI, 2]);
        }
        // wire pass-through under the far support
        translate([FX0 - 1, OY/2 - 7, FLOOR]) cube([FB_T + 2, 14, 7]);
        // USB-C slot, open to the top
        translate([-1, OY/2 - 6.25, USB_CZ - 3.75]) cube([BX0 + 1, 12.5, 50]);
        // wire notch, far end, open to the top
        translate([OX - WALL - 1, OY/2 - 6, TOP_Z - 8]) cube([WALL + 2, 12, 9]);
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
        // pry notch at the seam
        translate([OX/2 - 4, -0.01, LID_T - 1]) cube([8, 1.2, 1.01]);
        // skirt cut at both short ends (USB plug + wires); symmetric so the lid fits either way
        for (x0 = [WALL - 0.5, WALL + IX - LIP_T - FIT - 0.5])
            translate([x0, OY/2 - 7, LID_T + 0.01]) cube([LIP_T + FIT + 1, 14, LIP_DEPTH + 1]);
    }
}

if (part == "body") body();
else if (part == "lid") lid();
else { body(); translate([OX + 6, 0, 0]) lid(); }
