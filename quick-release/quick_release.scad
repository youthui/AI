// Magnetic push-button quick release v5 (key fob size)
// Magnets sit at the JOINT FACE (centre columns), not deep inside.
// Mechanism:
//   arms hang from the male roof -> pass the buttons -> enter the female
//   -> hooks catch under the female mouth lip.
//   Press both buttons -> arms bend inward -> hooks clear the lip -> pull apart.
// Units: mm. Modelled in assembled coordinates (female floor bottom at z=0).
part = "assembly";   // "female" | "male" | "assembly" | "section"

// ---- overall ----
D       = 10;     // outer diameter
// ---- magnets (disc) ----
mag_d   = 3;  mag_h = 2;  mag_clr = 0.1;
// ---- latch ----
r_lip   = 3.5;    // female mouth lip inner radius
lip_h   = 1.0;
clr     = 0.1;
hook_p  = 0.5;    // hook protrusion
hook_h  = 1.5;
arm_t   = 0.6;
arm_w   = 3.0;
slot    = 0.5;
f_floor = 1.0;    // female floor
end_gap = 0.5;    // arm tip to female floor
// ---- buttons / male ----
btn_gap   = 0.3;
btn_h     = 2.8;
btn_proud = 0.2;
flex_len  = 2.9;  // free arm length between button top and root
roof      = 1.5;
// ---- key-ring eyes ----
eye_hole = 4.0; eye_w = 7.0; eye_t = 3.0; eye_len = 6.5; eye_end = 1.2;

$fn = 96; e = 0.01;

// ---- derived ----
R       = D/2;
r_plug  = r_lip - clr;          // arm outer face
r_in    = r_plug - arm_t;       // arm inner face
r_hook  = r_plug + hook_p;
r_bore  = r_hook + clr;
z_tipA  = f_floor + end_gap;    // arm free end
z_hook1 = z_tipA + hook_h;      // latch face
z_ftop  = z_hook1 + lip_h;      // female top = joint face
z_btn0  = z_ftop + btn_gap;
z_btn1  = z_btn0 + btn_h;
z_root  = z_btn1 + flex_len;
L       = z_root + roof;        // body length

// cantilever (end load at button centre), hook beyond the load point
Lb = z_root - (z_btn0+z_btn1)/2;
Lh = z_root - z_hook1;
amp = 1 + 1.5*(Lh-Lb)/Lb;              // hook travel / button travel
need_hook = hook_p + clr;
y_btn = need_hook/amp;
defl = function(z) let(x=z_root-z) x<=Lb ? y_btn*x*x*(3*Lb-x)/(2*Lb*Lb*Lb)
                                          : y_btn*(1+1.5*(x-Lb)/Lb);
// centre columns: keep 0.1 clear of the bent arms
r_col_face = r_in - defl(z_ftop - mag_h) - 0.1;  // around the magnets
r_col_low  = r_in - defl(z_tipA) - 0.1;          // female column foot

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

module female(){
  difference(){
    union(){ cylinder(r=R,h=z_ftop); eye(0,-1); }
    translate([0,0,f_floor]) cylinder(r=r_bore,h=z_hook1-f_floor);         // bore
    translate([0,0,z_hook1-e]) cylinder(r=r_lip,h=lip_h+1);                 // mouth
    translate([0,0,z_ftop-0.4]) cylinder(r1=r_lip,r2=r_lip+0.4,h=0.4+e);    // chamfer
  }
  // centre column with magnet at the joint face
  difference(){
    union(){
      translate([0,0,f_floor-e]) cylinder(r=r_col_low,h=z_ftop-f_floor);
      translate([0,0,z_ftop-mag_h-0.6]) cylinder(r1=r_col_low,r2=r_col_face,h=0.6+e);
      translate([0,0,z_ftop-mag_h]) cylinder(r=r_col_face,h=mag_h-0.05);
    }
    translate([0,0,z_ftop-mag_h-0.05]) cylinder(d=mag_d+mag_clr,h=mag_h+1);
  }
}

module arm(s){
  intersection(){
    translate([s>0?0:-20,-20,-1]) cube([20,40,40]);
    union(){
      difference(){            // flex beam, roof -> tip
        intersection(){ translate([0,0,z_tipA]) cylinder(r=r_plug,h=z_root-z_tipA+e);
                        translate([-20,-arm_w/2,0]) cube([40,arm_w,40]); }
        cylinder(r=r_in,h=40);
      }
      intersection(){          // hook: flat face up, ramp down
        translate([-20,-arm_w/2,z_tipA]) cube([40,arm_w,hook_h]);
        difference(){ translate([0,0,z_tipA]) cylinder(r1=r_plug,r2=r_hook,h=hook_h);
                      cylinder(r=r_in,h=40); }
      }
      intersection(){          // button
        translate([-20,-arm_w/2,z_btn0]) cube([40,arm_w,btn_h]);
        difference(){ translate([0,0,z_btn0]) cylinder(r=R+btn_proud,h=btn_h);
                      cylinder(r=r_in,h=40); }
      }
    }
  }
}

module male(){
  difference(){
    union(){ translate([0,0,z_ftop]) cylinder(r=R,h=L-z_ftop); eye(L,1); }
    translate([0,0,z_ftop-e]) cylinder(r=r_in,h=z_root-z_ftop+e);             // cavity
    translate([-20,-(arm_w/2+slot),z_ftop-e]) cube([40,arm_w+2*slot,z_root-z_ftop+e]); // slots
  }
  for(s=[1,-1]) arm(s);
  // centre column hanging from the roof, magnet at the joint face
  difference(){
    translate([0,0,z_ftop+0.05]) cylinder(r=r_col_face,h=z_root-z_ftop);
    translate([0,0,z_ftop]) cylinder(d=mag_d+mag_clr,h=mag_h+0.05);
  }
}

module assembly(){ color("SteelBlue") female(); color("Orange") male(); }

if(part=="female") translate([0,0,eye_len]) female();
else if(part=="male") translate([0,0,L+eye_len]) rotate([180,0,0]) male();
else if(part=="assembly") assembly();
else if(part=="section") difference(){ assembly(); translate([-20,-40,-10]) cube([40,40,60]); }

echo(str("body L=",L," (female ",z_ftop,", male ",L-z_ftop,") total=",L+2*eye_len));
echo(str("button travel=",y_btn," hook travel=",need_hook," strain@root~",1.5*arm_t*y_btn/(Lb*Lb)*100,"%"));
echo(str("column r face=",r_col_face," low=",r_col_low," magnet wall=",r_col_face-(mag_d+mag_clr)/2));
echo(str("magnet gap at first contact (hook meets lip)~",z_ftop-z_tipA));
