"""Generate the teaching diagrams and analytic plots in the illustrated manual."""
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Rectangle, Circle, FancyArrowPatch

OUT = Path(__file__).resolve().parents[1] / "figures" / "reference"
OUT.mkdir(exist_ok=True, parents=True)
INK, BLUE, TEAL, ORANGE, GRAY = "#203747", "#315d89", "#00746f", "#ac502e", "#60737c"
LIGHT = "#e7f3f1"
plt.rcParams.update({"font.family":"DejaVu Sans","font.size":10,"text.color":INK,
                     "axes.labelcolor":INK,"xtick.color":GRAY,"ytick.color":GRAY,
                     "axes.edgecolor":"#a5b1b6","axes.titleweight":"semibold",
                     "axes.titlesize":12,"axes.titlelocation":"left","mathtext.fontset":"dejavusans"})

def paper(h):
    f,a=plt.subplots(figsize=(8,h)); a.set(xlim=(0,100),ylim=(0,h*12.5))
    a.set_aspect("equal"); a.axis("off"); f.subplots_adjust(0,0,1,1)
    return f,a

def label(a,x,y,s,size=10,color=INK,ha="center",weight="normal",**kw):
    a.text(x,y,s,ha=ha,va="center",fontsize=size,color=color,fontweight=weight,**kw)

def arrow(a,x,y,X,Y,color=INK,scale=12):
    a.add_patch(FancyArrowPatch((x,y),(X,Y),arrowstyle="-|>",color=color,
                linewidth=1.45,mutation_scale=scale,shrinkA=0,shrinkB=0))

def box(a,x,y,w,h,s,fill=LIGHT,edge=TEAL,fs=10):
    a.add_patch(FancyBboxPatch((x,y),w,h,boxstyle="round,pad=0.14,rounding_size=0.7",
                fc=fill,ec=edge,lw=1.3))
    label(a,x+w/2,y+h/2,s,fs)

def line(a,x,y,X,Y,color=INK):
    a.plot([x,X],[y,Y],color=color,lw=1.45,solid_capstyle="round")

def finish(f,name):
    f.savefig(OUT/name,dpi=220,bbox_inches="tight",pad_inches=.08,facecolor="white")
    plt.close(f)

def axes_style(a):
    a.grid(True,alpha=.23); a.spines[["right","top"]].set_visible(False)

def forces():
    f,a=paper(2.55)
    for x,title,force in [(25,"Hover equilibrium","19.62 N"),(72,"After the +0.4 N step","20.02 N")]:
        label(a,x,29.8,title,11,weight="semibold")
        a.add_patch(Rectangle((x-4,14),8,2.8,fc=INK,ec=INK))
        for sign in [-1,1]:
            line(a,x+sign*4,15.3,x+sign*9,16.5)
            line(a,x+sign*9,16.5,x+sign*9,18)
            line(a,x+sign*9-3,18,x+sign*9+3,18)
        arrow(a,x,17.2,x,25.4,TEAL,16); arrow(a,x,13.5,x,5.4,ORANGE,16)
        label(a,x+2,22.5,"T = "+force,9,TEAL,ha="left")
        label(a,x+2,8.3,"mg = 19.62 N",9,ORANGE,ha="left")
    label(a,25,2.1,"Net force   0 N",9)
    label(a,72,2.1,"Net force   +0.4 N",9)
    finish(f,"day08_force_balance.png")

def drag():
    b=np.linspace(0,7,701); f,ax=plt.subplots(1,2,figsize=(8,3.08),layout="constrained")
    for k,color,ls in [(0,GRAY,"--"),(.8,TEAL,"-"),(1.6,ORANGE,"-.")]:
        if k==0: v=.2*b;z=.1*b**2
        else:
            tau=2/k; v=.4/k*(-np.expm1(-b/tau));z=.4/k*(b+tau*np.expm1(-b/tau))
        for a,vals in zip(ax,(v,z)):
            a.plot(b,vals,color=color,ls=ls,lw=2,label=f"{k:g} N s/m")
    for a,title,ylab in zip(ax,("Vertical velocity","Altitude gained"),("Velocity (m/s)","Displacement (m)")):
        axes_style(a);a.set(xlabel="Time since force step (s)",ylabel=ylab,title=title)
        a.legend(fontsize=8,frameon=False)
    finish(f,"day09_drag_response.png")

def motor():
    f,ax=plt.subplots(figsize=(8,2.8),layout="constrained")
    t=np.linspace(0,1,501)
    ax.plot(t,.4*np.ones_like(t),"--",color=GRAY,label="Held target, +0.4 N")
    for tau,color in [(.15,TEAL),(.30,ORANGE)]:
        ax.plot(t,-.4*np.expm1(-t/tau),lw=2,color=color,label=f"Actual increment, τ = {tau:.2f} s")
        ax.plot(tau,.4*(1-np.exp(-1)),"o",color=color,ms=4)
    ax.set(xlabel="Time since command step (s)",ylabel="Thrust increment (N)",
           title="A first-order actuator reaches 63.2% of its target after one time constant")
    axes_style(ax);ax.legend(frameon=False,fontsize=8,loc="lower right")
    finish(f,"day10_motor_step.png")

def limits():
    f,a=paper(2.6)
    label(a,2,30,"Total thrust",10,ha="left",weight="bold")
    label(a,2,15,"Increment about hover",10,ha="left",weight="bold")
    for y,vals in [(23,("0 N","19.62 N","22 N")),(8,("−19.62 N","0 N","+2.38 N"))]:
        L,R=6,92; H=L+(R-L)*19.62/22
        line(a,L,y,H,y,BLUE);line(a,H,y,R,y,TEAL)
        for xx,ss in zip((L,H,R),vals):
            line(a,xx,y-1,xx,y+1)
            label(a,xx,y-3.2,ss,9)
    finish(f,"day11_thrust_limits.png")

def loop():
    f,a=paper(2.8); y=18
    label(a,3.0,y+3,"r (m)",9);arrow(a,1,y,9,y)
    a.add_patch(Circle((11,y),2,fc="white",ec=INK,lw=1.4));label(a,11,y,"Σ",10)
    label(a,8.8,y+2.5,"+",9);label(a,13.4,y-2.8,"−",10)
    arrow(a,13,y,21,y);label(a,17,y+3,"e (m)",9)
    box(a,21,14.8,13,6.4,"Controller")
    arrow(a,34,y,43,y);label(a,38.5,y+3.1,r"$u_c$ (N)",9)
    box(a,43,14.8,10,6.4,"Limit")
    arrow(a,53,y,60,y);label(a,56.5,y+3.1,r"$u_\ell$ (N)",9)
    box(a,60,14.8,11,6.4,"Actuator")
    arrow(a,71,y,77,y);label(a,73.5,y+3.1,"u (N)",9)
    a.add_patch(Circle((79,y),2,fc="white",ec=INK,lw=1.4));label(a,79,y,"+",10)
    arrow(a,81,y,84,y);box(a,84,14.8,10,6.4,"Vehicle")
    arrow(a,94,y,99,y);label(a,96,y+3.1,"z (m)",9)
    line(a,96,y,96,6);line(a,96,6,11,6);arrow(a,11,6,11,16)
    label(a,52,3,"Measured altitude returns to the negative input",9)
    arrow(a,79,29,79,20.1,ORANGE);label(a,79,32,"Load d (N)",9,ORANGE)
    finish(f,"day12_feedback_path.png")

def wiring():
    f,a=paper(3.02)
    y=23
    label(a,2.4,y+3.2,"Target",9);arrow(a,.5,y,9,y)
    for x in (11,55):
        a.add_patch(Circle((x,y),2,fc="white",ec=INK,lw=1.3)); label(a,x,y,"Σ",9)
        label(a,x-2.1,y+2.6,"+",9); label(a,x+2.4,y-2.8,"−",10)
    arrow(a,13,y,17,y);box(a,17,y-3.3,11,6.6,r"$1/\tau_m$")
    arrow(a,28,y,32,y);box(a,32,y-3.3,9,6.6,r"$1/s$")
    arrow(a,41,y,53,y);label(a,47,y+3.1,"u (N)",9)
    line(a,45,y,45,10);line(a,45,10,11,10);arrow(a,11,10,11,y-2)
    arrow(a,57,y,61,y);box(a,61,y-3.3,8,6.6,r"$1/m$")
    arrow(a,69,y,72,y);box(a,72,y-3.3,8,6.6,r"$1/s$")
    arrow(a,80,y,88,y);label(a,84,y+3.2,"v (m/s)",9)
    box(a,88,y-3.3,8,6.6,r"$1/s$");arrow(a,96,y,99.5,y);label(a,97.4,y+3.2,"z (m)",9)
    line(a,84,y,84,10);arrow(a,84,10,73,10)
    box(a,65,7.4,8,5.2,r"$k_d$");line(a,65,10,55,10);arrow(a,55,10,55,y-2)
    arrow(a,55,31.3,55,y+2,ORANGE);label(a,55,34.8,"Load d (N)",9,ORANGE)
    label(a,27,3.8,"Actuator integrates the thrust rate",9)
    label(a,73,3.8,"Vehicle integrates acceleration, then velocity",9)
    finish(f,"simulink_plant_wiring.png")

def pid():
    f,a=paper(3.2)
    for y,title,expr in [(31,"Current error",r"$K_p(r-z)$"),(20,"Accumulated error",r"$\dot I=K_i(r-z)+K_{aw}(u_\ell-u_c)$"),(9,"Measured motion",r"$K_D(z-q)/T_f$")]:
        label(a,2,y,title,10,ha="left")
        box(a,25,y-2.9,32,5.8,expr,fs=11)
    s=67
    line(a,57,31,s,31);arrow(a,s,31,s,22.2)
    arrow(a,57,20,s-2,20)
    line(a,57,9,s,9);arrow(a,s,9,s,17.8)
    a.add_patch(Circle((s,20),2,ec=INK,fc="white",lw=1.4));label(a,s,20,"Σ",10)
    label(a,s+2.2,24.2,"+",10);label(a,s-3.3,22.2,"+",10);label(a,s+2.2,16,"−",11)
    arrow(a,69,20,79,20);label(a,73,23,r"$u_c$",10)
    box(a,79,17,11,6,"Limit")
    arrow(a,90,20,98,20);label(a,95,23,r"$u_\ell$",10)
    label(a,25,2.8,r"Filter state: $T_f\dot q=z-q$, with $q(0)=z(0)$.",9,ha="left")
    finish(f,"day13_pid_branches.png")

def schedule():
    f,ax=plt.subplots(2,1,figsize=(8,3.3),sharex=True,layout="constrained")
    for a,v,col,unit,name in [(ax[0],[0,1,1,1,1],TEAL,"Altitude (m)","Reference"),
                              (ax[1],[0,0,-1,0,0],ORANGE,"Load (N)","Loaded case")]:
        a.step([0,1,12,16,30],v,where="post",color=col,lw=2.3,label=name)
        a.set_ylabel(unit);axes_style(a)
        if a is ax[1]:
            a.plot([0,30],[0,0],"--",color=GRAY,label="Clean twin")
        a.legend(loc="center right",frameon=False,fontsize=8)
    ax[0].set_ylim(-.2,1.4);ax[1].set_ylim(-1.3,.45)
    ax[0].set_title("Capstone inputs on a shared clock")
    ax[1].set(xlabel="Simulation time (s)",xticks=[0,1,5,12,16,20,25,30],xlim=(-.3,30))
    finish(f,"day14_event_schedule.png")

if __name__=="__main__":
    for draw in (forces,drag,motor,limits,loop,pid,wiring,schedule):
        draw()
