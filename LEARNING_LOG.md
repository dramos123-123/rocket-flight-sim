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

## Dec 23, 2026: Week 2, chunk 3 (the loop)

**What I built:** the main loop in `sim_v1.m`. Each pass looks up the thrust, finds the acceleration, then uses Euler's method to get the next velocity, height and time. It stops at apogee. I changed `T` and `a` to `T(k)` and `a(k)` so they get saved every step too.

**What I learned:**
- `while true ... end` repeats forever because `true` never changes. The only way out is `break`, which jumps straight to the line after the loop's `end`
- `while` is for when you don't know how many steps it takes; `for` is for a set number of steps
- `interp1(tc, Fc, t(k), 'linear', 0)` draws a straight line between the two nearest thrust points and reads off the value at t(k). The `0` is the answer for times outside the data (after 1.34 s), which is correct because the motor is burned out
- `a(k) = (T(k) - m*g)/m` has to be inside the loop because thrust changes every step
- `=` stores a value, `==` asks "is it equal?", and `&&` means both conditions must be true
- The pad check: at t = 0 the thrust is 0, so a(1) = -9.81 m/s^2 and the rocket would sink into the ground. `h(k) == 0` makes sure this only happens on the pad. If it only checked `a < 0`, it would zero out gravity for the whole coast, the rocket would never slow down, and the loop would never end
- The break needs both `t(k) > tc(end)` and `v(k) < 0`. Without the time check, a rocket sitting on the pad (v = 0 or slightly negative) could trigger it at the very start
- Velocity flips from +0.011 m/s at 17.24 s to -0.088 m/s at 17.25 s, and that flip is apogee
- Writing `x(k) = ...` saves the value in slot k. Writing `x = ...` overwrites it. MATLAB grows the list on its own
- T and a use `(k)` because they describe the step I'm on now. v, h and t use `(k+1)` because they're the prediction for the next step. Euler: use what's true now to predict what comes next
- The height line uses the new velocity `v(k+1)` (semi-implicit Euler), which is a little more accurate than using the old one
- `a` ends up with 1,725 values and `t` with 1,726, because the loop breaks right after making the last v, h and t, before it calculates a for that step
- During the coast a = -9.81 m/s^2 every step (only gravity). Peak acceleration is about 155 m/s^2, roughly 16 g

**Bug I hit:** after changing `a` to `a(k)`, I left plain `a` in two places (`a < 0` in the if, and `a*dt` in the velocity line). After the first step, `a` is a list, so `a < 0` gives a list of true/false values (&& needs exactly one), and `a*dt` is a list that can't fit into one slot of v. Fixed it by using `a(k)` everywhere.

**What confused me:**
- The `break` idea, and why the stop check needs the time part
- Why T and a use (k) but v and h use (k+1)
- Thought `a` had one fewer value because the 0 was repeated. It's actually because the loop stops before computing the last a


## Dec 25, 2026: Week 2, chunk 4 (printing the results)

**What I built:** the last part of `sim_v1.m`. It finds apogee, max velocity and time to apogee, then prints them next to OpenRocket's values.

**Results (thrust + gravity only, no drag):**

| | My sim | OpenRocket | Error |
|---|---|---|---|
| Apogee | 1364 m | 610 m | +124% |
| Max velocity | 156 m/s | 140 m/s | +12% |
| Time to apogee | 17.24 s | 10.49 s | +64% |

**What I learned:**
- `[apogee, iApo] = max(h)` gives two things: the biggest height, and which slot in the list it's in
- `t(iApo)` is the time at apogee, because the same slot in t, h and v describes the same moment
- `fprintf` prints text with blanks in it. The values after the comma fill the blanks in order
- `%.0f` means 0 decimals, `%.2f` means 2 decimals, and `\n` starts a new line
- The Workspace only shows values I name with `=`. That's why I added `vMax` and `tApo`
- `1.3641e+03` is the same number as 1364.1. `format shortG` changes how it's shown, not what's saved
- My apogee is more than double OpenRocket's because there's no drag yet. Max velocity is closer because it happens about 1.3 s in, before drag has had much time to act. Then the rocket coasts for many seconds with no air to slow it down

**What confused me / what I got wrong:**
- My first `fprintf` lines never closed the quote or the parentheses, so MATLAB couldn't tell where the text ended
- Didn't know what the codes inside the purple text did
- Expected max velocity and time to apogee to show up in the Workspace on their own
- Thought my numbers were only slightly off from OpenRocket

**Next:** plot height and velocity, do the hand check and dt test, then add drag.

## Dec 29, 2026: Week 2, plot + checks (Days 3 and 4)

**What I built:** altitude and velocity plots, plus two checks on my sim.

**What I learned:**
- plot(x, y) with two lists draws a curve, and with single numbers it draws one point
- Hand check: 1,344 m on paper vs 1,364 m in the sim, within 1.5%
- Convergence check: going from dt = 0.01 to 0.001 changes apogee by about 1 m, so 0.01 is small enough
- A computer can't take dt to 0, so I shrink it until the answer stops changing
- The big gap with OpenRocket is missing drag, not my step size

## Dec 30, 2026: Week 3, adding drag (sim_v2)

**What I built:** `sim_v2.m`, which adds drag to the flight model. Apogee dropped from 1,364 m to 616 m. OpenRocket says 610 m.

**What I learned:**
- Drag = 0.5 * rho * Cd * A * v^2, and it points against the motion, so it gets subtracted in `a(k)`
- `D(k)` has to be inside the loop, because the speed changes every step
- Drag uses v squared, so half the speed means a quarter of the drag (9 N at 70 m/s, about 2.25 N at 35 m/s)
- The drag force is biggest at max velocity, but almost all of the height is lost during the coast (about 741 m, compared to about 7 m while the motor burns)
- The v2 velocity line is steep right after burnout because drag and gravity both slow the rocket. It flattens later because drag fades and only gravity is left
- `.asv` files are MATLAB's autosave copies. The `.m` file is the real one

**What confused me / what I got wrong:**
- Put `D(k)` above the loop and used `v(k+1)` at first
- Left the v1 file name in the save line, so v2 saved over my v1 plot
- Thought most of the height was lost at max velocity

**Next:** add v2 to the README, then mass loss.


## Dec 31, 2026: Week 3, adding mass loss (sim_v3)

**What I built:** `sim_v3.m`, where the rocket gets lighter as the motor burns its propellant.

**Results:** apogee 616 m, max velocity 148 m/s, time to apogee 10.30 s.

**What I learned:**
- `t(k)/tc(end)` is how much of the burn is done, as a fraction. Multiply it by the propellant mass to get how much is gone
- `min(a, b)` keeps the smaller number. I used it to stop the fraction at 1 (100%), so the rocket doesn't keep losing mass after burnout
- I checked the mass by hand first: 1.496 kg at 0 s, 1.43865 kg at 0.67 s, 1.3813 kg at 5 s
- Same thrust with less mass means more acceleration, so max velocity went up from 144 to 148 m/s
- Apogee stayed the same because being lighter adds about 18 m during the burn, but takes away about 17 m in the coast, when drag slows a lighter rocket faster

**What confused me / what I got wrong:**
- Used `T(k)` (thrust) where I needed `t(k)` (time). MATLAB treats them as different variables
- Didn't know how to write the cap, then typed two commas inside `min`
- Thought a lighter rocket would be slowed less by drag. The drag force is the same at the same speed, but dividing by less mass slows it more

**Next:** air density that changes with height.


## Dec 31, 2026: Week 3, adding air density (sim_v4)

**What I built:** `sim_v4.m`, where the air gets thinner as the rocket climbs: `rho(k) = 1.225 * exp(-h(k)/8500)`.

**Results:** apogee 624 m, max velocity 148 m/s, time to apogee 10.41 s.

**What I learned:**
- Thinner air means less drag, so apogee went up 8 m and the rocket coasted a little longer
- Max velocity stayed at 148 m/s because it happens at about 96 m, where the air is only about 1% thinner. At apogee it's about 7% thinner
- `rho(k)` has to be used in `D(k)` too, so each step uses the density at that height
- A more realistic model can still land further from OpenRocket. My motor file has 9.2% more impulse than the certified value, which probably pushes the rocket too high

**What confused me / what I got wrong:**
- Thought acceleration was squared in the drag equation. It's velocity that's squared

**Next:** final comparison table and resume bullet.


## Jan 1, 2027: Testing the motor file (motor_test)

**What I built:** `motor_test.m`, a copy of `sim_v4.m` that I used to check if my motor file is why v4 was 2.3% too high.

**Results:**

| Motor | Apogee | Max velocity | Time to apogee |
|---|---|---|---|
| My file, 253.0 N s (v4) | 624 m | 148 m/s | 10.41 s |
| My file shrunk to the certified 231.7 N s | 567 m | 136 m/s | 10.06 s |
| Second H242T file, 243.9 N s (`AeroTech_H242T_long_burn.eng`) | 600 m | 139 m/s | 10.37 s |
| OpenRocket | 610 m | 140 m/s | 10.49 s |

**What I learned:**
- Shrinking the thrust to the certified value made the sim 7% too low, so that wasn't the right comparison
- There are two published thrust curves for the H242T. The second one burns for 1.60 s, the same as OpenRocket, so OpenRocket probably uses it
- With the second file, max velocity is within 1% and apogee is 1.6% low
- `Fc` is the whole thrust list, so `Fc = Fc * (231.7/253.0)` shrinks every value at once, with no loop and no `(k)`

**What confused me / what I got wrong:**
- Wanted to scale `Fc` inside the loop, which would shrink it again on every step
- Wrote `Fc(k)` before `k` existed
- Ran the script from the `data` folder, so MATLAB couldn't find `plots`

**Next:** finish the quiz on the pad check, `break` and `k` vs `k+1`, then the 3D flight animation.

## Jan 1, 2027: Parachute, wind and 3D animation (flight_3d)

**What I built:** `flight_3d.m`, which flies the rocket from launch to landing with a parachute and wind, then animates it in 3D and saves a video (`plots/flight_3d.mp4`). It uses the second H242T file (243.9 N s).

**Results:**

| | My sim | OpenRocket |
|---|---|---|
| Landing speed | 6.7 m/s | about 7.0 m/s |
| Total flight time | 98.8 s | about 100.8 s |
| Drift in a 2 m/s wind | about 177 m | not compared |

**What I learned:**
- Under the parachute, drag grows until it equals the weight, then the speed stays the same (terminal velocity)
- Drag has to be `v*abs(v)` so it points up when the rocket is falling
- The way down is a straight line in 3D because the fall speed and the wind are both steady
- Inside a loop, use `x(i)` for one moment. Outside a loop, use `x` for the whole list
- v4 is further from OpenRocket than v3 even though its physics is more realistic. Thinner air raises apogee, and v3 was already too high because of the motor file

**What confused me / what I got wrong:**
- Used the rocket's diameter instead of the parachute's for the parachute area
- Used `a(k) < 0` instead of `v(k) < 0` to check if the rocket is falling
- Expected the 3D path to be a parabola

**Limits:** the rocket goes straight up (no tilting into the wind), the parachute opens instantly at apogee, and the wind never changes.
