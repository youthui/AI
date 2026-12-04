// Magnetic quick release v6 - single push-button slide latch
// z = 0 is the joint face. Female below, male above.
// Female : centre boss with a neck groove + magnet in its top.
// Male   : recess + magnet in ceiling + horizontal slider (ring with hole).
//          Slider rests offset (+X) so the hole's -X edge sits in the neck
//          under the lip -> locked. Pressing the button (+X end) moves the
//          slider -X, the hole becomes concentric -> released.
//          Two curved spring arms on the slider push it back.
// Male is split in two halves on the XZ plane (y=0) so the slider can be
// enclosed; key load never passes through the glue joint.
// part = "female" | "male_a" | "male_b" | "slider" | "assembly" | "section" | "slot2d"
part = "assembly";

D = 12;
// magnets (disc)
mag_d = 5; mag_h = 4; mag_clr = 0.1;   // 5x2 magnets stacked x2 per side
// boss / latch
r_boss  = 3.6;   // lip radius
r_neck  = 3.0;
clr_b   = 0.15;  // boss radial clearance
eng_clr = 0.1;   // slider edge to neck clearance
m_floor = 0.8;   // male floor under the slider
sl_t    = 1.2;   // slider thickness
slot_h  = 1.4;   // slot height
lip_band= 0.3;   // full-radius band above neck
cham    = 0.6;   // boss top chamfer (45 deg)
roof    = 1.0;
f_base  = 1.5;   // female body below joint face
// slider
rail    = 0.8;   // ring width around the hole (>= 2 lines @0.4 nozzle)
btn_w   = 3.0;
btn_proud = 0.9; // button stands proud at rest
press_extra = 0.15;  // extra travel allowed beyond release point
// spring: vertical leaf inside the male (-X side), printed in the split plane
leaf_t   = 0.8;   // leaf thickness (X)  - 2 lines @0.4 nozzle
leaf_w   = 1.2;   // leaf width (Y), split 0.6 + 0.6 between the halves
leaf_pre = 0.1;   // preload against the slider at rest
leaf_top = 0.6;   // material above the leaf root (roof)
pclr    = 0.15;  // pocket clearance around moving parts
// eyes
eye_hole = 4.0; eye_w = 7.0; eye_t = 3.0; eye_len = 6.5; eye_end = 1.2;
// alignment pins (1.75 mm filament)
pin_d = 1.85; pin_len = 2.0;

$fn = 96; e = 0.01;

// ---- derived ----
R      = D/2;
r_rec  = r_boss + clr_b;            // male floor hole / recess
r_hole = r_rec;                     // slider hole
s0     = r_hole - (r_neck+eng_clr); // rest offset of slider (+X)
s_rel  = r_hole - r_boss - 0.0;     // offset at which boss is free (|s|<=this)
s1     = s_rel - press_extra;       // deepest press position
r_ro   = r_hole + rail;
z_s0 = m_floor; z_s1 = m_floor + slot_h;
h_boss = z_s1 + lip_band + cham;
z_mag0 = h_boss + 0.05;             // male magnet face
L_male = z_mag0 + mag_h + roof;
z_leaf_root = L_male - leaf_top;

function P(r,a) = [r*cos(a), r*sin(a)];
module sector(r0,r1,a0,a1,n=40){
  polygon(concat([for(i=[0:n]) P(r1,a0+(a1-a0)*i/n)], [for(i=[n:-1:0]) P(r0,a0+(a1-a0)*i/n)]));
}

// ---------- slider (2D, slider coords: origin = hole centre) ----------
module slider2d(){
  difference(){ circle(r=r_ro); circle(r=r_hole); }
  translate([r_hole-0.1, -btn_w/2]) square([R+btn_proud-s0-(r_hole-0.1), btn_w]);
}
module slider(){ linear_extrude(sl_t) slider2d(); }

// ---------- pocket in the male slot layer (2D, male coords) ----------
module pocket2d(){
  hull(){ for(s=[s0, s1-0.05]) translate([s,0]) circle(r=r_ro+pclr); }   // ring sweep
  translate([0, -(btn_w/2+pclr)]) square([R+5, btn_w+2*pclr]);           // button channel
}

// leaf spring (male coords). Tip bears on the slider's -X edge.
x_leaf_in  = s0 - r_ro + leaf_pre;          // leaf inner face at rest (overlaps slider by preload)
x_leaf_out = x_leaf_in - leaf_t;
z_leaf0    = z_s0 + 0.2;                    // leaf tip (just above male floor)
module leaf(){
  translate([x_leaf_out, -leaf_w/2, z_leaf0]) cube([leaf_t, leaf_w, z_leaf_root - z_leaf0 + e]);
}
module leaf_cavity(){
  // room for the leaf to bend outward (-X) by the full travel
  translate([x_leaf_out - (s0-s1) - 0.25, -(leaf_w/2+pclr), z_s0])
    cube([x_leaf_in - x_leaf_out + (s0-s1) + 0.25 + 0.3, leaf_w+2*pclr, z_leaf_root - z_s0]);
}

// ---------- eye ----------
module eye(z0,d){
  hz = eye_len - eye_end - eye_hole/2;
  translate([0,0,z0]) scale([1,1,d]) difference(){
    hull(){
      translate([-eye_w/2,-eye_t/2,-0.5]) cube([eye_w,eye_t,0.5+e]);
      translate([-(eye_w/2-1),-eye_t/2,eye_len-e]) cube([eye_w-2,eye_t,e]);
      translate([0,0,hz]) rotate([90,0,0]) cylinder(d=eye_w,h=eye_t,center=true);
    }
    translate([0,0,hz]) rotate([90,0,0]) cylinder(d=eye_hole,h=eye_t+1,center=true);
    for(m=[1,-1]) translate([0,m*(eye_t/2),hz]) rotate([m*90,0,0]) cylinder(d1=eye_hole+0.8,d2=eye_hole-0.01,h=0.4+e);
  }
}

// ---------- female ----------
module female(){
  difference(){
    union(){
      translate([0,0,-f_base]) cylinder(r=R,h=f_base);
      eye(-f_base,-1);
      cylinder(r=r_boss,h=z_s0+e);                                   // base
      translate([0,0,z_s0]) cylinder(r=r_neck,h=slot_h+e);           // neck
      translate([0,0,z_s1]) cylinder(r=r_boss,h=lip_band+e);         // lip
      translate([0,0,z_s1+lip_band]) cylinder(r1=r_boss,r2=r_boss-cham,h=cham); // cam
    }
    translate([0,0,h_boss-mag_h]) cylinder(d=mag_d+mag_clr,h=mag_h+1);
  }
}

// ---------- male (whole, before split) ----------
module male_body(){
  difference(){
    union(){ cylinder(r=R,h=L_male); eye(L_male,1); }
    translate([0,0,-e]) cylinder(r=r_rec,h=z_mag0+e);                 // floor hole + recess
    translate([0,0,z_s0]) linear_extrude(slot_h) pocket2d();          // slider pocket
    translate([0,0,z_mag0-e]) cylinder(d=mag_d+mag_clr,h=mag_h+e);    // magnet
    leaf_cavity();
    for(z=[z_mag0+0.9, L_male-roof-0.9]) translate([R-1.6,0,z]) rotate([90,0,0])
      cylinder(d=pin_d,h=2*pin_len,center=true);                     // alignment pins (+X side; -X holds the leaf)
  }
  leaf();
}
module male_a(){ intersection(){ male_body(); translate([-20,0,-20]) cube([40,20,60]); } }
module male_b(){ intersection(){ male_body(); translate([-20,-20,-20]) cube([40,20,60]); } }

module assembly(){
  color("SteelBlue") female();
  color("Orange") male_body();
  color("Crimson") translate([s0,0,z_s0+0.05]) slider();
}

if(part=="female")      translate([0,0,f_base+eye_len]) female();
else if(part=="male_a") rotate([90,0,0]) male_a();      // print on split face
else if(part=="male_b") rotate([-90,0,0]) male_b();
else if(part=="slider") slider();
else if(part=="assembly") assembly();
else if(part=="section") difference(){ assembly(); translate([-20,-40,-20]) cube([40,40,60]); }
else if(part=="slot2d"){ color("Orange") difference(){ circle(r=R); circle(r=r_rec); pocket2d();
                           projection(cut=true) translate([0,0,-(z_s0+0.6)]) leaf_cavity(); }
                         color("DarkOrange") projection(cut=true) translate([0,0,-(z_s0+0.6)]) leaf();
                         color("Crimson") translate([s0,0]) slider2d();
                         color("SteelBlue") circle(r=r_neck); }

// ---- checks ----
trav  = s0 - s_rel;
Lleaf = z_leaf_root - (z_s0 + sl_t/2);
E = 2000; I = leaf_w*pow(leaf_t,3)/12;
echo(str("lengths: female=",f_base," male=",L_male," body=",f_base+L_male," total=",f_base+L_male+2*eye_len));
echo(str("latch engagement=",r_boss-(r_neck+eng_clr)," release travel=",trav," max travel=",s0-s1));
echo(str("button proud at rest=",btn_proud," when released=",btn_proud-trav));
echo(str("leaf L=",Lleaf," strain@max~",1.5*leaf_t*(s0-s1+leaf_pre)/(Lleaf*Lleaf)*100,"% force at release(PETG E2GPa)~",
         3*E*I*(trav+leaf_pre)/pow(Lleaf,3)/9.81*1000,"g"));
echo(str("min feature: rail=",rail," leaf=",leaf_t," slider t=",sl_t));
echo(str("wall outside leaf cavity=", R-(-(x_leaf_out-(s0-s1)-0.25)), " (at y=0)"));
echo(str("wall outside ring pocket @45deg ~", R - (s0*cos(45)+sqrt(pow(r_ro+pclr,2)-pow(s0*sin(45),2)))));
