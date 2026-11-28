// 3x3 MX hand-wired macropad, tiny RP2040 board embedded in the back wall.
// Three printed parts, screws through all of them into nuts in the base:
//
//   cover         6.3  perimeter frame, one big key window, countersunk screws (print face-down)
//   switch plate  1.5  MX cutouts
//   base         14.3  floor + walls + corner columns + support posts + PCB slots + nut pockets
//
// openscad -D 'part="base"' -o stl/base.stl macropad.scad    (base | switch_plate | cover | assembly)
part = "assembly";

/* ---------- tested values from the coupons ---------- */
sw_hole    = 14.1;      // MX plate cutout (middle option)
nut_af     = 4.8;  nut_t = 1.3;
nut_clear  = 0.2;       // largest option
nut_pocket = 1.8;       // pocket depth from the bottom: nut sits 0.5 recessed
nut_ceil   = 1.0;       // material above the nut pocket
head_d = 4.4; bore_d = 2.7; plate_bore = 2.6; csk_d = head_d + 0.3;   // countersink was good

/* ---------- stack ---------- */
base_t  = nut_pocket + nut_ceil;   // 2.8 floor
cav_h   = 11.5;                    // cavity depth above the floor (as on the steel version)
plate_t = 1.5;
cover_t = 6.3;                     // 4.8 spacer + 1.5 top plate, now one part
tub_h   = base_t + cav_h;
total_h = tub_h + plate_t + cover_t;
screw_len = total_h - (nut_pocket - nut_t);   // cut screws to this, head included

/* ---------- footprint ---------- */
pitch = 19.05; cols = 3; rows = 3;
outer = 72; wall = 2.4; corner_r = 3;
screw_off = 5; col_size = 10;
win_w = cols*pitch; win_h = rows*pitch; win_r = 1.0;   // cover window

/* ---------- support posts under the switch plate (stop flex) ---------- */
post_d = 3.0;
// at web intersections and mid-webs around the centre key; none near the board
posts = [[-9.525,-9.525],[9.525,-9.525],[-9.525,0],[9.525,0],[0,-9.525]];   // board occupies the back

/* ---------- RP2040 board (measured) ---------- */
pcb_l = 23.5; pcb_w = 18.0; pcb_t = 1.2;
usb_w = 8.8;  usb_h = 3.1;     // socket body, sitting on the TOP face of the PCB (assumption)
usb_proj = 1.1;                // socket sticks out past the PCB edge
usb_recess = 0.5;              // socket front face sits this far inside the outer wall face
pcb_lift = 1.5;                // PCB bottom above the floor (room for underside parts)
slot_clear = 0.1;              // slot clearance around the PCB
lip = 0.8;                     // side slot depth / how far the guide blocks overlap the PCB
usb_clear = 0.2;               // extra around the socket hole
usb_trim  = 0.1;               // opening height reduced by this (taken off the bottom)
usb_r     = 0.5;               // corner rounding of the opening
stop_h    = 0.3;               // catch height above the PCB bottom face (small: PCB rides over it)
slot_up   = 0.4;               // extra headroom above the PCB in slots/pocket so it can lift over the catch

$fn = 48;
echo(total_h=total_h, screw_len=screw_len);

module rrect(s, r, h) {
    translate([-s/2, -s/2, 0]) hull() for (x=[r, s-r], y=[r, s-r]) translate([x,y,0]) cylinder(r=r, h=h);
}
corners = [for (x=[-1,1], y=[-1,1]) [x*(outer/2-screw_off), y*(outer/2-screw_off)]];
module bores(d, h) { for (c=corners) translate([c[0], c[1], -1]) cylinder(d=d, h=h+2); }
module col_blocks(h) { for (c=corners) translate([c[0]-col_size/2, c[1]-col_size/2, -1]) cube([col_size, col_size, h+2]); }
module window(h) {
    translate([-win_w/2, -win_h/2, -1]) hull() for (x=[win_r, win_w-win_r], y=[win_r, win_h-win_r]) translate([x,y,0]) cylinder(r=win_r, h=h+2);
}

// PCB geometry (shared so slots and block line up)
wall_in  = outer/2 - wall;                    // inner face of back wall (y)
pcb_edge = outer/2 - usb_recess - usb_proj;   // y of PCB front edge (socket side)
pcb_rear = pcb_edge - pcb_l;
pcb_z0   = base_t + pcb_lift;                 // PCB bottom
blk_top  = pcb_z0 + pcb_t + slot_up + 0.8;

module base() {
    difference() {
        union() {
            difference() {
                rrect(outer, corner_r, tub_h);
                difference() {
                    translate([0,0,base_t]) rrect(outer-2*wall, 0.8, cav_h+1);
                    col_blocks(tub_h+2);
                }
            }
            // support posts (0.15 short so the plate sits on the walls first)
            for (p = posts) translate([p[0], p[1], base_t-0.01]) cylinder(d=post_d, h=cav_h-0.15+0.01);
            pcb_catch();
            // PCB guide blocks (slots cut below)
            for (m=[0,1]) mirror([m,0,0])
                translate([pcb_w/2-lip, pcb_rear-0.5, base_t-0.01])
                    cube([lip+slot_clear+1.6, wall_in-(pcb_rear-0.5)+0.01, blk_top-base_t+0.01]);
        }
        // nut pockets (from the bottom) and screw bores
        for (c = corners) translate([c[0], c[1], -0.01]) cylinder(d=(nut_af+nut_clear)/cos(30), h=nut_pocket+0.01, $fn=6);
        bores(bore_d, tub_h);
        // side slots for the PCB edges, open at the rear so it slides in
        for (m=[0,1]) mirror([m,0,0])
            translate([pcb_w/2-lip-0.01, pcb_rear-1, pcb_z0-slot_clear])
                cube([lip+slot_clear*2+0.01, wall_in-(pcb_rear-1)+0.5, pcb_t+slot_clear+slot_up]);
        // pocket in the back wall holding the PCB's front end
        translate([-(pcb_w/2+slot_clear), wall_in-0.5, pcb_z0-slot_clear])
            cube([pcb_w+2*slot_clear, pcb_edge+slot_clear-(wall_in-0.5), pcb_t+slot_clear+slot_up]);
        // USB socket hole through the thin front lip
        // starts in the cavity (not inside the wall) so the socket body, which sits on top of
        // the PCB, has a clear path all the way out. Rounded corners, 0.1 mm shorter.
        usb_open();
    }
}
module usb_open() {
    ow = usb_w + usb_clear;
    oh = usb_h + 2*usb_clear - usb_trim;
    oz = pcb_z0 + pcb_t - usb_clear + usb_trim;
    y0 = wall_in - 1;
    hull() for (x=[-ow/2+usb_r, ow/2-usb_r], z=[oz+usb_r, oz+oh-usb_r])
        translate([x, y0, z]) rotate([-90,0,0]) cylinder(r=usb_r, h=outer/2-y0+1);
}
// low ramped catch behind the PCB's rear edge: the board rides up the ramp and drops in behind it
module pcb_catch() {
    z_t = pcb_z0 + stop_h;
    y_f = pcb_rear - 0.15;                 // vertical face, just behind the PCB rear edge
    L   = (z_t - base_t) * 1.5;            // ramp length
    w   = pcb_w - 2*lip;
    translate([-w/2, 0, 0]) rotate([90,0,90]) linear_extrude(w)
        polygon([[y_f-L, base_t-0.01], [y_f, base_t-0.01], [y_f, z_t], [y_f-0.4, z_t]]);
}
module switch_plate() {
    difference() {
        rrect(outer, corner_r, plate_t);
        for (i=[0:cols-1], j=[0:rows-1]) translate([(i-(cols-1)/2)*pitch - sw_hole/2, (j-(rows-1)/2)*pitch - sw_hole/2, -1]) cube([sw_hole, sw_hole, plate_t+2]);
        bores(plate_bore, plate_t);
    }
}
module cover() {
    difference() {
        rrect(outer, corner_r, cover_t);
        window(cover_t);
        bores(plate_bore, cover_t);
        cd = (csk_d - plate_bore)/2;
        for (c=corners) translate([c[0], c[1], cover_t-cd]) cylinder(d1=plate_bore, d2=csk_d, h=cd+0.001);
    }
}

if (part == "base") base();
else if (part == "switch_plate") switch_plate();
else if (part == "cover") translate([0,0,cover_t]) rotate([180,0,0]) cover();   // face-down
else {
    color("#444") base();
    color("#999") translate([0,0,tub_h]) switch_plate();
    color("#444") translate([0,0,tub_h+plate_t]) cover();
}
