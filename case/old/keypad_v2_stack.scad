// 3x3 MX hand-wired keypad, RP2040-Zero. 5-layer sandwich, screws through all
// layers into nuts embedded in the base.
//
//  5  top plate        1.5   perimeter frame, one big key window, countersunk screws
//  4  top spacer       4.8   perimeter frame, same window
//  3  switch plate     1.5   14 mm MX cutouts
//  2  electronics      11.5  hollow frame, board, wiring, USB cutout
//  1  base             2.0   nut pockets from the bottom, board cradle on top
//
// openscad -D 'part="L1_base"' -o out/L1_base.stl keypad.scad   (L1..L5, coupon_nut, coupon_plate, assembly)
part = "assembly";

/* ---------- layer thicknesses ---------- */
base_t = 2.0;   // 1.5 would leave no room for a nut pocket
elec_t = 11.5;
plate_t = 1.5;  // MX latch thickness
spc_t  = 4.8;
top_t  = 1.5;
total_h = base_t + elec_t + plate_t + spc_t + top_t;

/* ---------- footprint ---------- */
pitch = 19.05; cols = 3; rows = 3;
outer = 72; wall = 2.4; corner_r = 3;
screw_off = 5;          // screw centre from outer edges
col_size  = 10;         // solid corner block around each screw in the frame layers

/* ---------- switches / keys ---------- */
sw_hole  = 14.0;        // MX plate cutout (confirm with coupon_plate)
win_pad  = 0.0;         // extra margin on the single key window in layers 4 and 5
win_w = cols*pitch + win_pad;  // 57.15: full key array, keycaps are ~18 in a 19.05 pitch
win_h = rows*pitch + win_pad;
win_r = 1.0;

/* ---------- screws / nuts ---------- */
head_d = 4.4; bore_d = 2.7; plate_bore = 2.6; csk_d = head_d + 0.3;
nut_af = 4.8; nut_t = 1.3;
nut_clear  = 0.05;      // confirm with coupon_nut
nut_pocket = 1.5;       // from the bottom face; base_t - nut_pocket = ceiling
screw_len  = total_h - (nut_pocket - nut_t);   // cut screws to this (head included)

/* ---------- RP2040-Zero, USB-C toward +Y ---------- */
pcb_l = 23.3; pcb_w = 17.9; pcb_t = 1.6;
rail_h = 2.0;
usb_w = 13; usb_h = 7.5;
usb_z = rail_h + pcb_t + 1.7;   // centre, measured from bottom of layer 2

$fn = 48;
echo(total_h=total_h, screw_len=screw_len);

module rrect(s, r, h) {
    translate([-s/2, -s/2, 0]) hull() for (x=[r, s-r], y=[r, s-r]) translate([x,y,0]) cylinder(r=r, h=h);
}
corners = [for (x=[-1,1], y=[-1,1]) [x*(outer/2-screw_off), y*(outer/2-screw_off)]];
module keys(hs, h, z0=-1) {
    for (i=[0:cols-1], j=[0:rows-1]) translate([(i-(cols-1)/2)*pitch - hs/2, (j-(rows-1)/2)*pitch - hs/2, z0]) cube([hs, hs, h+2]);
}
module window(h) {
    translate([-win_w/2, -win_h/2, -1]) hull() for (x=[win_r, win_w-win_r], y=[win_r, win_h-win_r])
        translate([x,y,0]) cylinder(r=win_r, h=h+2);
}
module bores(d, h) { for (c=corners) translate([c[0], c[1], -1]) cylinder(d=d, h=h+2); }
module csk_holes(t) {
    bores(plate_bore, t);
    cd = (csk_d - plate_bore)/2;
    for (c=corners) translate([c[0], c[1], t-cd]) cylinder(d1=plate_bore, d2=csk_d, h=cd+0.001);
}
module col_blocks(h) {
    for (c=corners) translate([c[0]-col_size/2, c[1]-col_size/2, -1]) cube([col_size, col_size, h+2]);
}
module nut_pockets(clear, depth=nut_pocket) {
    for (c=corners) translate([c[0], c[1], -0.01]) cylinder(d=(nut_af+clear)/cos(30), h=depth+0.01, $fn=6);
}

/* ---------- layers (each starts at z=0) ---------- */
module L1_base() {
    difference() {
        rrect(outer, corner_r, base_t);
        nut_pockets(nut_clear);
        bores(bore_d, base_t);
    }
    // board cradle on top of the base
    y1 = outer/2 - wall - 0.2; y0 = y1 - pcb_l - 0.4;
    for (m=[0,1]) mirror([m,0,0]) {
        translate([pcb_w/2-1.5, y0, base_t-0.01]) cube([2.9, y1-y0, rail_h+0.01]);
        translate([pcb_w/2+0.2, y0, base_t-0.01]) cube([1.2, y1-y0, rail_h+pcb_t+2.5]);
    }
    translate([-5, y0-1.2, base_t-0.01]) cube([10, 1.2, rail_h+pcb_t+2.5]);
}
module L2_electronics() {
    difference() {
        rrect(outer, corner_r, elec_t);
        difference() {
            translate([0,0,-1]) rrect(outer-2*wall, 0.8, elec_t+2);
            col_blocks(elec_t);
        }
        bores(bore_d, elec_t);
        translate([-usb_w/2, outer/2-wall-0.1, usb_z-usb_h/2]) cube([usb_w, wall+0.2, usb_h]);
    }
}
module L3_switch_plate() {
    difference() { rrect(outer, corner_r, plate_t); keys(sw_hole, plate_t); bores(plate_bore, plate_t); }
}
module L4_top_spacer() {
    difference() { rrect(outer, corner_r, spc_t); window(spc_t); bores(bore_d, spc_t); }
}
module L5_top_plate() {
    difference() { rrect(outer, corner_r, top_t); window(top_t); csk_holes(top_t); }
}

/* ---------- test coupons (same pocket/ceiling and plate geometry as the real parts) ---------- */
nut_tests = [0.0, 0.1, 0.2];
module coupon_nut() {
    sp = 11;
    difference() {
        translate([-sp/2, -sp/2, 0]) cube([sp*len(nut_tests), sp, base_t]);
        for (i=[0:len(nut_tests)-1]) translate([i*sp, 0, 0]) {
            translate([0,0,-0.01]) cylinder(d=(nut_af+nut_tests[i])/cos(30), h=nut_pocket+0.01, $fn=6);
            translate([0,0,-0.01]) cylinder(d=bore_d, h=base_t+0.1);
            translate([0, -4.2, base_t-0.4]) linear_extrude(1) text(str(i), size=2.0, halign="center", valign="center");
        }
    }
}
sw_tests = [14.0, 14.1, 14.2];
module coupon_plate() {
    sp = 18; w = sp*len(sw_tests) + 14;
    difference() {
        translate([-sp/2, -10, 0]) cube([w, 20, plate_t]);
        for (i=[0:len(sw_tests)-1]) translate([i*sp, 0, -1]) translate([-sw_tests[i]/2, -sw_tests[i]/2, 0]) cube([sw_tests[i], sw_tests[i], plate_t+2]);
        translate([len(sw_tests)*sp - 1, 0, 0]) csk_holes_at(plate_t);
        for (i=[0:len(sw_tests)-1]) translate([i*sp, -8.7, plate_t-0.4]) linear_extrude(1) text(str(i), size=1.6, halign="center", valign="center");
    }
}
module csk_holes_at(t) {
    translate([0,0,-0.01]) cylinder(d=plate_bore, h=t+0.02);
    cd = (csk_d - plate_bore)/2;
    translate([0,0,t-cd]) cylinder(d1=plate_bore, d2=csk_d, h=cd+0.001);
}

/* ---------- output ---------- */
if (part == "L1_base") L1_base();
else if (part == "L2_electronics") L2_electronics();
else if (part == "L3_switch_plate") L3_switch_plate();
else if (part == "L4_top_spacer") L4_top_spacer();
else if (part == "L5_top_plate") translate([0,0,top_t]) rotate([180,0,0]) L5_top_plate();   // face-down
else if (part == "coupon_nut") coupon_nut();
else if (part == "coupon_plate") translate([0,0,plate_t]) rotate([180,0,0]) coupon_plate(); // face-down
else {
    color("#444") L1_base();
    z1 = base_t;            color("#c8a96a") translate([0,0,z1]) L2_electronics();
    z2 = z1 + elec_t;       color("#999")    translate([0,0,z2]) L3_switch_plate();
    z3 = z2 + plate_t;      color("#c8a96a") translate([0,0,z3]) L4_top_spacer();
    z4 = z3 + spc_t;        color("#444")    translate([0,0,z4]) L5_top_plate();
}
