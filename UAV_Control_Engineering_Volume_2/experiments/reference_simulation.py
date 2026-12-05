"""Independent reference. Run with Python 3, NumPy, SciPy and Matplotlib.
All outputs are simulated references. The actuator state is TOTAL force and the
derivative filter follows velocity; the MATLAB implementation uses increments
and filtered altitude. Input edges are explicit integration boundaries.
"""
from pathlib import Path
import csv
import sys
import numpy as np
import scipy
from scipy.integrate import solve_ivp, cumulative_trapezoid
from scipy.linalg import expm
from scipy import signal
from numpy.polynomial import Polynomial as P
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "results" / "reference"
FIG = ROOT / "figures" / "reference"
OUT.mkdir(parents=True, exist_ok=True)
FIG.mkdir(parents=True, exist_ok=True)
M, G = 2., 9.81
WEIGHT = M * G
CAP = [(0,0,0,0),(1,1,0,0),(12,1,-1,0),(16,1,0,0)]
BENCH = [(0,0,0,0),(1,0,0,.4)]
STRESS = [(0,0,0,0),(1,4,0,0),(5,0,0,0)]
NAMES = "t_s r_m d_N ff_N z_m v_mps e_m I_N uc_N ul_N u_N T_N clipped".split()
METRICS = ("rise_s settle_s overshoot_pct pre_error_m final_error_m peak_request_N "
           "peak_limited_N peak_actual_delta_N peak_total_N sat_s load_peak_m recovery_s").split()
checks = []


def check(name, residual, limit, units):
    checks.append((name, residual, limit, units))
    if not np.isfinite(residual) or abs(residual) > limit:
        raise ValueError(f"{name}: {residual} exceeds {limit} {units}")


def save_rows(name, header, rows):
    with (OUT / name).open("w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(header)
        writer.writerows(rows)


def run(events=CAP, stop=30, drag=.8, tau=.15, limits=True, gains=(4.512,1.152,4.88),
        kaw=2., step=.01, rk4=False, initial=(0.,0.)):
    kp, ki, kd = gains
    tf = .06
    t = np.arange(round(stop/step)+1)*step
    x = np.zeros((len(t),5))
    # z, v, total actuator force, integral force, filtered velocity
    state = np.array([*initial, WEIGHT, 0., 0.])
    inputs = np.zeros((len(t),3))
    for j,(start,r,d,ff) in enumerate(events):
        end = events[j+1][0] if j+1 < len(events) else stop
        a, b = round(start/step), round(end/step)
        grid = t[a:b+1]
        def rate(_, s):
            z,v,T,I,w = s
            raw = ff + kp*(r-z) + I - kd*w
            target = min(22.,max(0.,WEIGHT+raw)) if limits else WEIGHT+raw
            actual = T if tau else target
            return np.array([v,(actual-WEIGHT-drag*v+d)/M,
                             (target-T)/tau if tau else 0.,
                             ki*(r-z)+kaw*(target-WEIGHT-raw), (v-w)/tf])
        if rk4:
            x[a] = state
            for n in range(a,b):
                q1 = rate(0,state)
                q2 = rate(0,state+step*q1/2)
                q3 = rate(0,state+step*q2/2)
                q4 = rate(0,state+step*q3)
                state = state+step*(q1+2*q2+2*q3+q4)/6
                x[n+1] = state
        else:
            sol = solve_ivp(rate,(grid[0],grid[-1]),state,method="DOP853",t_eval=grid,
                            rtol=1e-11,atol=1e-13,max_step=.04)
            if not sol.success:
                raise RuntimeError(sol.message)
            x[a:b+1] = sol.y.T
            state = sol.y[:,-1]
        inputs[a:b+1] = [r,d,ff]
    r,d,ff = inputs.T
    z,v,T,I,w = x.T
    raw = ff+kp*(r-z)+I-kd*w
    limited = np.clip(raw,-WEIGHT,22-WEIGHT) if limits else raw
    total = T if tau else WEIGHT+limited
    data = [t,r,d,ff,z,v,r-z,I,raw,limited,total-WEIGHT,total,abs(raw-limited)>1e-9]
    return dict(zip(NAMES,data))


def metrics(y, clean):
    t,z = y["t_s"],y["z_m"]
    track = (t>=1)&(t<12)
    tt,zz = t[track]-1,z[track]
    def first(time, mask):
        idx = np.flatnonzero(mask)
        return time[idx[0]] if len(idx) else np.nan
    def stay(time,mask):
        bad = np.flatnonzero(~mask)
        i = bad[-1]+1 if len(bad) else 0
        return time[i] if i<len(time) and time[-1]-time[i]>=1 else np.nan
    delta = z-clean["z_m"]
    post = t>=16
    return [first(tt,zz>=.9)-first(tt,zz>=.1), stay(tt,abs(1-zz)<=.02),
            100*max(0,max(zz)-1), np.mean(1-z[(t>=11)&(t<12)]),
            np.mean(1-z[t>=29]),max(abs(y["uc_N"])),max(abs(y["ul_N"])),
            max(abs(y["u_N"])),max(y["T_N"]),np.diff(t)@y["clipped"][:-1],
            max(abs(delta[t>=12])),stay(t[post]-16,abs(delta[post])<=.02)]


def plot(file, panels):
    fig, axes = plt.subplots(len(panels),1,figsize=(9,3*len(panels)),layout="constrained")
    for ax,(heading,unit,lines) in zip(np.atleast_1d(axes),panels):
        for t,y,name in lines:
            ax.plot(t,y,label=name,linewidth=1.6)
        ax.set(title=heading,ylabel=unit,xlabel="Time (s)")
        ax.grid(alpha=.25)
        ax.legend(loc="best",fontsize=8,ncol=2)
    fig.savefig(FIG/file,dpi=145)
    plt.close(fig)


def main():
    zero = (0,0,0)
    conditions = dict(events=BENCH,stop=6,gains=zero,kaw=0,limits=False)
    ideal = run(**conditions,drag=0,tau=0)
    t=ideal["t_s"]; b=np.maximum(0,t-1)
    check("V08 ideal displacement",max(abs(ideal["z_m"]-.1*b*b)),1e-8,"m")
    check("V08 ideal velocity",max(abs(ideal["v_mps"]-.2*b)),1e-8,"m/s")
    hover=run([(0,0,0,0)],3,gains=zero,initial=(1,0))
    check("V08 hover",max(abs(hover["z_m"]-1)),1e-8,"m")
    drag=run(**conditions,tau=0)
    check("V09 drag velocity",max(abs(drag["v_mps"]+.5*np.expm1(-b/2.5))),1e-8,"m/s")
    check("V09 drag altitude",max(abs(drag["z_m"]-.5*(b+2.5*np.expm1(-b/2.5)))),1e-8,"m")
    lag=run(**conditions)
    check("V10 actuator exponential",max(abs(lag["u_N"]+.4*np.expm1(-b/.15))),1e-8,"N")
    # Exact affine propagation in physical [z,v,u,1] coordinates for held U.
    A=np.array([[0,1,0,0],[0,-.4,.5,0],[0,0,-1/.15,.4/.15],[0,0,0,0]])
    phi=expm(A*.01); state=np.array([0,0,0,1.]); exact=np.zeros((len(t),3))
    for i in range(101,len(t)):
        state=phi@state; exact[i]=state[:3]
    check("V10 cascade matrix exponential",max(abs(lag["z_m"]-exact[:,0])),1e-8,"m")
    bench=run([(0,0,0,0),(1,0,0,5)],4,gains=zero,kaw=0)
    check("V11 limited exponential",max(abs(bench["u_N"]+2.38*np.expm1(-np.maximum(0,bench["t_s"]-1)/.15))),1e-8,"N")
    wind=run(STRESS,24,kaw=0); aw=run(STRESS,24)
    day12=run([(0,0,0,0),(1,1,0,0),(20,1,-.4,0)],45,tau=0,limits=False,gains=(2,0,0),kaw=0)
    # Under P feedback z''+0.4z'+z = r+d/2. Unit step with zero IC.
    def response(elapsed):
        wd=np.sqrt(.96); a=np.maximum(0,elapsed)
        return 1-np.exp(-.2*a)*(np.cos(wd*a)+.2*np.sin(wd*a)/wd)
    t12=day12["t_s"]
    check("V12 exact forced P response",max(abs(day12["z_m"]-response(t12-1)+.2*response(t12-20))),1e-8,"m")
    runs={}; rows=[]
    for name,drag_k,tau,limit in [("ideal",0,0,False),("drag",.8,0,False),
                                  ("lag_drag",.8,.15,False),("limited",.8,.15,True)]:
        cond=dict(drag=drag_k,tau=tau,limits=limit)
        y=run(**cond); quiet=[(a,r,0,f) for a,r,d,f in CAP]
        clean=run(quiet,**cond); runs[name]=y
        rows.append([name,*metrics(y,clean)])
        for suffix,trace in [("",y),("_clean",clean)]:
            save_rows(f"capstone_{name}{suffix}.csv",NAMES,zip(*(trace[n].astype(float) for n in NAMES)))
    y=runs["limited"]; t=y["t_s"]
    # Compare different methods and reduce fixed step while holding reporting times.
    for step in [.01,.005]:
        rk=run(step=step,rk4=True); stride=round(.01/step)
        check(f"V14 RK4 h={step:g} altitude",max(abs(rk["z_m"][::stride]-y["z_m"])),2e-5,"m")
        check(f"V14 RK4 h={step:g} actual thrust",max(abs(rk["u_N"][::stride]-y["u_N"])),2e-4,"N")
    check("V14 total thrust bound violation",max(0,max(y["T_N"]-22),max(-y["T_N"])),1e-8,"N")
    check("V14 signed final-window error",abs(rows[-1][5]),.01,"m")
    # Integrate external load exactly on each interval. Trapezoids are used only for continuous u,v.
    impulse=cumulative_trapezoid(y["u_N"]-.8*y["v_mps"],t,initial=0)
    impulse+=np.r_[0,np.cumsum(y["d_N"][:-1]*np.diff(t))]
    check("V14 momentum balance",max(abs(2*y["v_mps"]-impulse)),3e-4,"N s")
    # Unconstrained PID characteristic polynomial collected independently.
    # Den(s) = s(1+Tf*s)(tau*s+1)(m*s^2+k*s) + numerator(Cy).
    s=P([0,1]); poly=s*(1+.06*s)*(1+.15*s)*(2*s*s+.8*s)+(4.512*s+1.152)*(1+.06*s)+4.88*s*s
    poles=poly.roots()
    check("V13 unstable pole excess above -0.1/s",max(0,max(poles.real)+.1),1e-10,"1/s")
    design_rows=[]
    gain_panels=[]
    for plant,k,tm in [("ideal",0.,0.),("refined",.8,.15)]:
        heights=[]; efforts=[]
        for scale in [.75,1.,1.35]:
            kp,ki,kd=4.512*scale**2,1.152*scale**3,4.88*scale
            denom=s*(1+.06*s)*(1+tm*s)*(2*s*s+k*s)+(kp*s+ki)*(1+.06*s)+kd*s*s
            numer=(kp*s+ki)*(1+.06*s)
            rightmost=max(denom.roots().real)
            if rightmost>=0:
                raise ValueError("unstable linear design")
            current=run([(0,0,0,0),(1,1,0,0)],18,k,tm,False,(kp,ki,kd),0)
            # Unit-step transfer-function calculation in canonical coordinates.
            heights.append((current["t_s"],current["z_m"],f"Scale {scale:g}"))
            efforts.append((current["t_s"],current["uc_N"],f"Scale {scale:g}"))
            idx=current["t_s"]>=1
            _,tfz=signal.step((numer.coef[::-1],denom.coef[::-1]),T=current["t_s"][idx]-1)
            residual=max(abs(tfz-current["z_m"][idx]))
            check(f"V13 {plant} scale {scale:g} transfer response",residual,1e-7,"m")
            design_rows.append([plant,scale,kp,ki,kd,rightmost,
                                100*max(0,max(current["z_m"])-1),max(abs(current["uc_N"])),residual])
        gain_panels.append((f"Reference simulation | {plant.capitalize()} vehicle","Altitude (m)",
                            [(current["t_s"],current["r_m"],"Reference")]+heights))
        if plant=="refined":
            gain_panels.append(("Refined vehicle | Unlimited requests","Requested increment (N)",
                                efforts+[(current["t_s"],np.full_like(current["t_s"],2.38),"Available upper increment")]))
    plot("day13_gain_sweep.png",gain_panels)
    bypass=run(**{**conditions,"limits":True})
    check("V11 inactive limit",max(abs(bypass["u_N"]-lag["u_N"])),1e-8,"N")
    sustained=run([(0,0,0,0),(1,1,0,0),(12,1,-1,0)],60)
    check("V14 sustained feasible load: final tracking",abs(sustained["e_m"][-1]),1e-6,"m")
    check("V14 sustained feasible load: integral trim",abs(sustained["I_N"][-1]-1),1e-6,"N")
    save_rows("gain_sweep.csv",["plant","scale","kp","ki","kd","rightmost_pole_per_s",
                                "overshoot_pct","peak_request_N","tf_residual_m"],design_rows)
    save_rows("capstone_metrics.csv",["model",*METRICS],rows)
    save_rows("verification.csv",["test","absolute_residual","threshold","unit"],checks)
    save_rows("linear_poles.csv",["real_per_s","imag_per_s"],zip(poles.real,poles.imag))
    save_rows("windup.csv",["case","I_at_5s_N","z_at_5s_m","peak_z_m","final_z_m","max_abs_I_N"],
              [(k,a["I_N"][500],a["z_m"][500],max(a["z_m"]),a["z_m"][-1],max(abs(a["I_N"])))
               for k,a in [("off",wind),("back_calculation",aw)]])
    plot("day11_windup.png",[("Reference simulation | Integrator memory","Integral force (N)",
         [(a["t_s"],a["I_N"],k) for k,a in [("No anti-windup",wind),("Back-calculation",aw)]]),
         ("Response to command release","Altitude (m)",[(aw["t_s"],aw["r_m"],"Reference"),
         (aw["t_s"],aw["z_m"],"Back-calculation"),(wind["t_s"],wind["z_m"],"No anti-windup")])])
    plot("day14_capstone.png",[("Reference simulation | One-metre altitude demand","Altitude (m)",
         [(t,y["r_m"],"Reference")]+[(t,a["z_m"],k) for k,a in runs.items()]),
         ("Full model | Force histories","Force (N)",[(t,y[n],k) for n,k in
         [("uc_N","Requested increment"),("ul_N","Limited increment"),("u_N","Actual increment"),("d_N","External load")]]),
         ("Full model | Effect of the load","Displacement (m)",[(t,y["z_m"]-clean["z_m"],"Loaded minus clean")])])
    print("Python",sys.version.split()[0],"NumPy",np.__version__,"SciPy",scipy.__version__,"Matplotlib",matplotlib.__version__)
    print(len(checks),"checks passed")
    for row in rows: print(row)


if __name__=="__main__":
    main()
