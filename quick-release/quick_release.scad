// Magnetic push-button quick release v2 (key fob size)
// Buttons are flush with the outer surface, OUTSIDE the socket.
// Mechanism: arm rooted at male tip -> hook catches female mouth lip
//            -> arm continues out of the socket as a button.
//            Press both buttons -> hooks move inward -> clear lip -> pull out.
// Units: mm. Modelled in assembled coordinates (female base at z=0).
part = "assembly";   // "female" | "male" | "assembly" | "section"

// ---- overall ----
D      = 10;     // outer diameter
roof   = 1.5;    // male top wall above the arm cavity
// ---- magnets (disc) ----
mag_d  = 4;  mag_h = 1;  mag_clr = 0.1;
// ---- key-ring eyes (separate tabs on both ends) ----
eye_hole = 4.0;   // hole diameter
eye_w    = 7.0;   // tab width
eye_t    = 3.0;   // tab thickness
eye_len  = 6.5;   // tab length beyond body
eye_end  = 1.2;   // material beyond hole (flat end, prints on bed)
// ---- latch ----
r_lip   = 3.4;   // female mouth lip inner radius
lip_h   = 1.0;   // lip axial thickness
clr     = 0.1;   // radial clearance
hook_p  = 0.5;   // hook protrusion beyond plug surface
hook_h  = 1.5;
arm_t   = 0.8;   // arm thickness (flex part)
arm_w   = 3.0;
slot    = 0.5;
cap_h   = 1.2;   // male tip cap (holds magnet)
// ---- buttons ----
btn_gap = 0.3;   // gap between female top and button
btn_h   = 2.8;   // button axial length
btn_proud = 0.2; // button stands proud of the surface

$fn = 96; e = 0.01;

R       = D/2;
r_plug  = r_lip - clr;                 // plug passes the lip
r_hook  = r_plug + hook_p;
r_bore  = r_hook + clr;
r_in    = r_plug - arm_t;              // arm inner face
z_bore0 = 1.0 + mag_h;                  // bore floor (1.0 floor under magnet)
z_ftop  = 10.5;                         // female top
z_lip0  = z_ftop - lip_h;
z_tip   = z_bore0 + 0.1;                // male tip
z_root  = z_tip + cap_h;                // arm root
z_hook0 = z_lip0 - hook_h;
z_btn0  = z_ftop + btn_gap;
z_btn1  = z_btn0 + btn_h;
z_cav1  = z_btn1 + slot;
L       = z_cav1 + roof;             // assembled body length (derived)

// eye tab extending from the body end at z0, direction d (+1 up / -1 down)
module eye(z0,d){
  hz = eye_len - eye_end - eye_hole/2;            // hole centre from body end
  translate([0,0,z0]) scale([1,1,d]) difference(){
    hull(){
      translate([-eye_w/2,-eye_t/2,-0.5]) cube([eye_w,eye_t,0.5+e]);       // root (into body)
      translate([-(eye_w/2-1),-eye_t/2,eye_len-e]) cube([eye_w-2,eye_t,e]); // flat end
      translate([0,0,hz]) rotate([90,0,0]) cylinder(d=eye_w,h=eye_t,center=true);
    }
    translate([0,0,hz]) rotate([90,0,0]) cylinder(d=eye_hole,h=eye_t+1,center=true);
    // chamfer hole edges so the ring slides in
    for(m=[1,-1]) translate([0,m*(eye_t/2),hz]) rotate([m*90,0,0]) cylinder(d1=eye_hole+0.8,d2=eye_hole-0.01,h=0.4+e,center=false);
  }
}

module female(){
  difference(){
    union(){ cylinder(r=R,h=z_ftop); eye(0,-1); }
    translate([0,0,z_bore0-mag_h]) cylinder(d=mag_d+mag_clr,h=mag_h+e);
    translate([0,0,z_bore0]) cylinder(r=r_bore,h=z_lip0-z_bore0);
    translate([0,0,z_lip0-e]) cylinder(r=r_lip,h=lip_h+1);
    translate([0,0,z_ftop-0.4]) cylinder(r1=r_lip,r2=r_lip+0.4,h=0.4+e);   // entry chamfer
  }
}

module side(s){ // half-space selector for +X / -X
  translate([s>0?0:-20,-20,-1]) cube([20,40,40]);
}

module arm(s){
  intersection(){
    side(s);
    union(){
      // flex part
      difference(){
        intersection(){ translate([0,0,z_root-e]) cylinder(r=r_plug,h=z_btn0-z_root+e);
                        translate([-20,-arm_w/2,0]) cube([40,arm_w,40]); }
        cylinder(r=r_in,h=40);
      }
      // hook: flat face up (against lip), ramp down (insertion)
      intersection(){
        translate([-20,-arm_w/2,z_hook0]) cube([40,arm_w,hook_h]);
        difference(){ translate([0,0,z_hook0]) cylinder(r1=r_plug,r2=r_hook,h=hook_h);
                      cylinder(r=r_in,h=40); }
      }
      // button (outside the socket)
      intersection(){
        translate([-20,-arm_w/2,z_btn0]) cube([40,arm_w,btn_h]);
        difference(){ translate([0,0,z_btn0]) cylinder(r=R+btn_proud,h=btn_h);
                      cylinder(r=r_in,h=40); }
      }
    }
  }
}

module male(){
  union(){
    difference(){
      union(){
        translate([0,0,z_ftop]) cylinder(r=R,h=L-z_ftop);   // body
        eye(L,1);
        translate([0,0,z_tip])  cylinder(r=r_plug,h=z_ftop-z_tip+e); // plug
      }
      // inner cavity for arm travel
      translate([0,0,z_root]) cylinder(r=r_in,h=z_cav1-z_root);
      // slots freeing the arms (through plug and body)
      translate([-20,-(arm_w/2+slot),z_root]) cube([40,arm_w+2*slot,z_cav1-z_root]);
      // magnet pocket
      translate([0,0,z_tip-e]) cylinder(d=mag_d+mag_clr,h=mag_h+e);
      // tip chamfer
      translate([0,0,z_tip-e]) difference(){ cylinder(r=r_plug+1,h=0.4); cylinder(r1=r_plug-0.4,r2=r_plug,h=0.4); }
    }
    for(s=[1,-1]) arm(s);
    // arms are fused to the cap at the root
  }
}

module assembly(){ color("SteelBlue") female(); color("Orange") male(); }

if(part=="female") translate([0,0,eye_len]) female();
else if(part=="male") translate([0,0,L+eye_len]) rotate([180,0,0]) male();   // print body-end down
else if(part=="assembly") assembly();
else if(part=="section") difference(){ assembly(); translate([-20,-40,-1]) cube([40,40,40]); }

// ---- checks (cantilever, end-load approx.) ----
Lh = z_lip0 - z_root;                     // root -> latch face
Lb = (z_btn0+z_btn1)/2 - z_root;          // root -> button centre
need_hook = hook_p + clr;                 // hook travel to clear lip
ratio = Lh*Lh*(3*Lb-Lh)/(2*Lb*Lb*Lb);
need_btn = need_hook/ratio;
echo(str("body length=",L," total length=",L+2*eye_len));
echo(str("hook engagement=",r_hook-r_lip," hook travel=",need_hook,
         " button travel=",need_btn," arm room=",r_in,
         " strain@root~",1.5*arm_t*need_btn/(Lb*Lb)*100,"%"));
