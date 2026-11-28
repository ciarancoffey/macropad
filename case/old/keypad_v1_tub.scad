// 3x3 MX hand-wired keypad, RP2040-Zero, countersunk screws into embedded nuts
// Parts: base() (tub with nut pockets) and plate() (switch plate with countersinks)
// Usage:  openscad -D 'part="base"' -o base.stl keypad.scad
//         openscad -D 'part="plate"' -o plate.stl keypad.scad

part = "assembly";   // "base" | "plate" | "assembly"

/* ---------- measured / chosen parameters (mm) ---------- */
pitch      = 19.05;     // MX key spacing
cols = 3; rows = 3;
sw_hole    = 14.0;      // MX plate cutout (test print; try 14.0-14.2)
plate_t    = 1.5;       // MX switches latch correctly at 1.5 mm
outer      = 72;        // outside square size
wall       = 2.4;
corner_r   = 3;

screw_len  = 20;        // overall length of CSK screw (head included)
screw_d    = 2.4;
head_d     = 4.4;
bore_d     = 2.7;       // clearance bore through base column
plate_bore = 2.6;       // hole in plate under the countersink
csk_d      = head_d + 0.3;

nut_af     = 4.8;       // across flats, measured
nut_t      = 1.3;
nut_clear  = 0.05;      // press fit. Increase to 0.15 if too tight.
nut_pocket = 1.5;       // pocket depth from the bottom face

total_h    = screw_len + (nut_pocket - nut_t);  // screw tip ends flush with nut
tub_h      = total_h - plate_t;
floor_t    = 2.0;
screw_off  = 5;         // screw centre from outer edges
col_size   = 10;        // corner column block

/* RP2040-Zero (23.3 x 17.9) with USB-C at +Y end */
pcb_l = 23.3; pcb_w = 17.9; pcb_t = 1.6;
rail_h = 2.0;           // standoff under the board
usb_w  = 13; usb_h = 7.5; usb_z = 6.2;   // cutout in back wall (fat plug overmolds)

$fn = 48;

module rrect(s, r, h) {
    translate([-s/2, -s/2, 0]) hull() for (x=[r, s-r], y=[r, s-r])
        translate([x, y, 0]) cylinder(r=r, h=h);
}
corners = [for (x=[-1,1], y=[-1,1]) [x*(outer/2-screw_off), y*(outer/2-screw_off)]];

module base() {
    difference() {
        rrect(outer, corner_r, tub_h);
        // cavity, minus corner columns, plus board mounts
        difference() {
            translate([0,0,floor_t]) rrect(outer-2*wall, 0.8, tub_h);
            for (c = corners) translate([c[0], c[1], 0])
                translate([-col_size/2,-col_size/2,0]) cube([col_size, col_size, tub_h-0.01]);
        }
        // nut pockets (from the bottom) and screw bores
        for (c = corners) translate([c[0], c[1], 0]) {
            translate([0,0,-0.01]) cylinder(d=(nut_af+nut_clear)/cos(30), h=nut_pocket+0.01, $fn=6);
            translate([0,0,-0.01]) cylinder(d=bore_d, h=tub_h+0.1);
        }
        // USB-C cutout, back wall (+Y)
        translate([-usb_w/2, outer/2-wall-0.1, usb_z-usb_h/2]) cube([usb_w, wall+0.2, usb_h]);
    }
    // board cradle (re-add after cavity cut). Board back edge sits at the wall.
    y1 = outer/2 - wall - 0.2;        // board rear edge
    y0 = y1 - pcb_l - 0.4;
    for (m=[0,1]) mirror([m,0,0]) {
        // ledge under the board edge (1.5 mm of board overlap)
        translate([pcb_w/2-1.5, y0, floor_t-0.01]) cube([2.9, y1-y0, rail_h+0.01]);
        // side wall
        translate([pcb_w/2+0.2, y0, floor_t-0.01]) cube([1.2, y1-y0, rail_h+pcb_t+2.5]);
    }
    // front stop
    translate([-5, y0-1.2, floor_t-0.01]) cube([10, 1.2, rail_h+pcb_t+2.5]);
}

module plate() {
    difference() {
        union() {
            rrect(outer, corner_r, plate_t);
            // locating lip, sits inside the tub walls
            translate([0,0,-2]) difference() {
                translate([0,0,0]) {
                    difference() {
                        translate([-(outer-2*wall-0.3)/2, -(outer-2*wall-0.3)/2, 0])
                            cube([outer-2*wall-0.3, outer-2*wall-0.3, 2.01]);
                        translate([-(outer-2*wall-0.3-2.4)/2, -(outer-2*wall-0.3-2.4)/2, -1])
                            cube([outer-2*wall-0.3-2.4, outer-2*wall-0.3-2.4, 4]);
                    }
                }
                for (c = corners) translate([c[0]-(col_size+0.4)/2, c[1]-(col_size+0.4)/2, -1])
                    cube([col_size+0.4, col_size+0.4, 4]);
            }
        }
        // switch cutouts
        for (i=[0:cols-1], j=[0:rows-1])
            translate([(i-(cols-1)/2)*pitch, (j-(rows-1)/2)*pitch, -3])
                translate([-sw_hole/2, -sw_hole/2, 0]) cube([sw_hole, sw_hole, plate_t+6]);
        // countersunk screw holes (90 deg cone, head flush)
        for (c = corners) translate([c[0], c[1], 0]) {
            translate([0,0,-0.01]) cylinder(d=plate_bore, h=plate_t+0.02);
            cd = (csk_d-plate_bore)/2;
            translate([0,0,plate_t-cd]) cylinder(d1=plate_bore, d2=csk_d, h=cd+0.001);
        }
    }
}

/* ---------- test coupons ---------- */
// Nut coupon: same geometry as a real corner column (1.5 mm pocket from the
// bottom, 1.5 mm ceiling, 2.7 mm bore). Pockets labelled 0,1,2 = extra clearance.
nut_tests = [0.0, 0.1, 0.2];
module coupon_nut() {
    sp = 11;
    difference() {
        translate([-sp/2, -sp/2, 0]) cube([sp*len(nut_tests), sp, 3]);
        for (i=[0:len(nut_tests)-1]) translate([i*sp, 0, 0]) {
            translate([0,0,-0.01]) cylinder(d=(nut_af+nut_tests[i])/cos(30), h=nut_pocket+0.01, $fn=6);
            translate([0,0,-0.01]) cylinder(d=bore_d, h=3.1);
            translate([0, -4.0, 3-0.4]) linear_extrude(1) text(str(i), size=2.5, halign="center", valign="center");
        }
    }
}
// Plate coupon: switch holes at several sizes + one countersink, 1.5 mm thick.
sw_tests = [14.0, 14.1, 14.2];
module coupon_plate() {
    sp = 18;
    w = sp*len(sw_tests) + 14;
    difference() {
        translate([-sp/2, -10, 0]) cube([w, 20, plate_t]);
        for (i=[0:len(sw_tests)-1]) translate([i*sp, 0, -1])
            translate([-sw_tests[i]/2, -sw_tests[i]/2, 0]) cube([sw_tests[i], sw_tests[i], plate_t+2]);
        // countersink hole (head must sit flush with this top face)
        translate([len(sw_tests)*sp - 1, 0, 0]) {
            translate([0,0,-0.01]) cylinder(d=plate_bore, h=plate_t+0.02);
            cd = (csk_d-plate_bore)/2;
            translate([0,0,plate_t-cd]) cylinder(d1=plate_bore, d2=csk_d, h=cd+0.001);
        }
        for (i=[0:len(sw_tests)-1]) translate([i*sp, -8.7, plate_t-0.4])
            linear_extrude(1) text(str(i), size=1.6, halign="center", valign="center");
    }
}

if (part == "base") base();
else if (part == "coupon_nut") coupon_nut();
else if (part == "coupon_plate") translate([0,0,plate_t]) rotate([180,0,0]) coupon_plate();
else if (part == "plate") translate([0,0,plate_t]) rotate([180,0,0]) plate();  // print face-down
else {
    base();
    translate([0,0,tub_h]) plate();
}
