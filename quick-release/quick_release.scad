// Magnetic push-button quick release (key fob size)
// Units: mm.  part = "female" | "male" | "assembly" | "section"
part = "assembly";

// ---- Main size ----
D        = 10;    // outer diameter
L_body   = 20;    // assembled body length (excl. eyes)
L_female = 11;    // female (socket) length

// ---- Magnets (disc) ----
mag_d    = 4;     // magnet diameter
mag_h    = 2;     // magnet thickness
mag_clr  = 0.1;   // pocket clearance (diameter)

// ---- Fit ----
wall     = 1.3;   // female wall
clr      = 0.1;   // radial clearance plug/bore
base_f   = 3;     // female floor thickness

// ---- Latch tongue (on male) ----
tube_wall = 0.8;  // = tongue thickness
tongue_w  = 3.0;
slot      = 0.5;  // U-slot width
cap_h     = 2.4;  // tip cap holding magnet
hook_h    = 1.6;  // hook axial height
hook_out  = 0.7;  // hook protrusion beyond plug surface
win_clr   = 0.2;  // window clearance

// ---- Key-ring eyes ----
eye_len  = 4;
eye_t    = 2.6;
eye_hole = 2.2;

$fn = 96;
e = 0.01;

// derived
R      = D/2;
r_bore = R - wall;
r_plug = r_bore - clr;
bore_d = L_female - base_f;          // bore depth
tube_l = bore_d - 0.2;               // plug length (0.2 gap at magnets)
L_male = L_body - L_female;
tip    = tube_l - cap_h - slot;      // tongue free end (male coords)
hook_z0 = tip - hook_h;              // latch face (male coords)

module eye(){
  difference(){
    hull(){
      translate([-eye_t/2,-R*0.6,0]) cube([eye_t,R*1.2,e]);
      translate([0,0,-eye_len+eye_hole/2+0.8]) rotate([0,90,0]) cylinder(d=eye_hole+2.4,h=eye_t,center=true);
    }
    translate([0,0,-eye_len+eye_hole/2+0.8]) rotate([0,90,0]) cylinder(d=eye_hole,h=eye_t+1,center=true);
  }
}

module female(){
  // window position in female coords (male is inverted)
  wz1 = L_female - hook_z0;                 // top edge = latch face
  wz0 = L_female - tip - win_clr;
  difference(){
    union(){ cylinder(r=R,h=L_female); eye(); }
    translate([0,0,base_f]) cylinder(r=r_bore,h=bore_d+e);
    translate([0,0,base_f-mag_h-0.05]) cylinder(d=mag_d+mag_clr,h=mag_h+0.1);
    // lead-in chamfer
    translate([0,0,L_female-0.6]) cylinder(r1=r_bore,r2=r_bore+0.6,h=0.6+e);
    // button windows (+X / -X)
    for(s=[1,-1]) translate([s*(R-wall/2-0.5),0,(wz0+wz1)/2])
      cube([wall+1.2, tongue_w+2*win_clr, wz1-wz0], center=true);
  }
}

module tongue_cut(s){
  // U-slot freeing a tongue on side s (+1/-1)
  difference(){
    translate([s>0?0:-r_plug-1,-(tongue_w/2+slot),-e]) cube([r_plug+1, tongue_w+2*slot, tip+slot+e]);
    translate([s>0?0:-r_plug-1,-tongue_w/2,-1]) cube([r_plug+1, tongue_w, tip+1]);
  }
}

module hook(s){
  // flat latch face at hook_z0, ramp toward tip for insertion
  intersection(){
    translate([s>0?0:-r_plug-hook_out-1,-tongue_w/2,hook_z0]) cube([r_plug+hook_out+1,tongue_w,hook_h]);
    translate([0,0,hook_z0]) cylinder(r1=r_plug+hook_out, r2=r_plug+0.05, h=hook_h);
  }
}

module male(){
  difference(){
    union(){
      translate([0,0,-L_male]) cylinder(r=R,h=L_male);
      translate([0,0,-L_male]) rotate([180,0,0]) eye();
      cylinder(r=r_plug,h=tube_l);
      for(s=[1,-1]) hook(s);
    }
    // hollow so tongues can flex inward (extends 1 mm into body)
    translate([0,0,-1]) cylinder(r=r_plug-tube_wall,h=tube_l-cap_h+1);
    for(s=[1,-1]) tongue_cut(s);
    // magnet pocket in tip cap (ledge holds magnet)
    translate([0,0,tube_l-mag_h-0.05]) cylinder(d=mag_d+mag_clr,h=mag_h+0.1);
    translate([0,0,tube_l-cap_h-e]) cylinder(d=mag_d-1,h=cap_h);
    // tip chamfer
    translate([0,0,tube_l-0.4]) difference(){ cylinder(r=r_plug+1,h=1); cylinder(r1=r_plug,r2=r_plug-0.4,h=0.4+e); }
  }
}

module assembly(){
  color("SteelBlue") female();
  color("Orange") translate([0,0,L_female]) rotate([180,0,0]) male();
}

if(part=="female") female();
else if(part=="male") male();
else if(part=="assembly") assembly();
else if(part=="section") difference(){ assembly(); translate([-20,-40,-20]) cube([40,40,60]); }

// print info
echo(str("tongue L=",tip," t=",tube_wall," deflect needed=",hook_out+clr,
         " strain~",1.5*tube_wall*(hook_out+clr)/(tip*tip)*100,"%"));
echo(str("latch overlap (radial)=", r_plug+hook_out-r_bore));
echo(str("total length incl. eyes=", L_body+2*eye_len));
