# Learning Log

Notes on what I learned, what confused me, and how I fixed it while building this sim.

## Dec 23, 2026: Week 2, physics + chunk 1 (setup)

**What I built:** started `sim_v1.m`, my first flight model (thrust + gravity only, no drag). Chunk 1 loads the rocket data and motor thrust curve and sets the constants (g, m, dt).

**Physics I learned:**
- Only two forces for now: thrust T up and weight m*g down, so F_net = T - m*g
- Newton's 2nd law rearranged: a = (T - m*g) / m
- Velocity is the derivative of height (v = dh/dt) and acceleration is the derivative of velocity (a = dv/dt), so v = integral of a dt and h = integral of v dt
- Euler's method: use the derivative definition but don't take the limit. a ≈ (v_new - v_old)/dt, rearranged gives v_new = v_old + a*dt (same idea for h_new = h_old + v_new*dt)
- Chaining all the steps together is a Riemann sum: v = v0 + Σ a*dt. dt is the width of each rectangle, so a smaller dt gets closer to the real integral
- After burnout a = -g is constant, so I can integrate the coast by hand: apogee = h_b + v_b^2/(2g). That's where the hand check formula comes from
- We loop instead of using MATLAB's `integral` because thrust is measured data (27 points), not a formula. In Week 3, drag depends on v, so a needs v to be found. That makes it a differential equation, which is why we'll switch to `ode45`

**Code I learned (chunk 1):**
- `clear; clc; close all` clears the workspace, the Command Window and any open figures, so every run starts fresh
- `rocketParams` is a script: it just runs its lines and drops the variables into the workspace
- `readEng(...)` is a function: the filename goes in the parentheses as the input, and `[tc, Fc] =` catches the two outputs (times and thrusts)
- `tc` and `Fc` mean thrust **curve** time and force. The "c" keeps them separate from `t`, which is the flight time the loop builds
- `dt` = how many seconds each step lasts (0.01 s). `k` = which step I'm on (1, 2, 3, ...). They're linked by t = (k - 1)*dt
- Settings like `dt` go at the top so I can change them in one place
- A semicolon at the end of a line stores the value without printing it. Leaving it off prints the value, which is handy for debugging

**Chunk 1 details (from quizzing myself):**
- g = 9.81 m/s^2 is standard gravity (9.80665 rounded). Units are m/s per second because acceleration is the derivative of velocity. At 1,364 m it's only about 0.04% weaker, so treating it as constant is fine
- `m` = 1.496 kg includes the motor and its propellant. The propellant is 0.1147 kg, so the rocket really ends up about 7.7% lighter at burnout (1.381 kg). I'm ignoring that until Week 3
- The thrust file points are about 0.05 s apart, 5 times bigger than dt = 0.01 s. `interp1` fills in the steps between them
- With dt = 0.1 s the loop would only check the thrust 13 times during the 1.34 s burn, and apogee comes out about 80 m too low
- In `rocketParams.m`: mLiftoff, d, Cd and the `or...` results come from OpenRocket, mProp comes from the .eng header, and A = pi*(d/2)^2 is calculated by MATLAB
- `rocket` is a struct (a variable with named fields), and the dot gets one field out, like `rocket.mLiftoff`
- After chunk 1 the Workspace has 10 variables: rocket, orApogee, orMaxV, orTApo, orBurnout, tc, Fc, g, m, dt
- `'data/AeroTech_H242T.eng'` is a relative path: MATLAB looks for it starting from the Current Folder. Run the script from a different folder and it can't find the file (or rocketParams and readEng) and errors out
- The thrust file has 9.2% more impulse than the certified motor, so it will make my apogee too high

**What confused me / what I got wrong:**
- Thought k was the same as dt. k is a step counter, dt is a time
- Didn't know why the thrust variables had a "c" after them
- Wasn't sure where the Σ goes. Each single step has no sum, the sum only appears when you add up every step
- Didn't know what the semicolon warning in the editor meant
- Guessed the rocket gets 80% lighter, but it's only about 7.7% (0.1147 kg of propellant out of 1.496 kg)
- Mixed up the effect of the extra impulse with drag. They're separate: more impulse means a higher apogee
- Thought a relative path decided where things get saved. It actually decides where MATLAB looks for files

**Questions for next time:**
- How does `ode45` take a function as an input?
