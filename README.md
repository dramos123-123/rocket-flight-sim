# rocket-flight-sim
MATLAB flight simulation of an L1 high power rocket, checked against OpenRocket.

## Results

| Version | What I added | Apogee | Error | Max velocity | Error | Time to apogee | Error |
|---|---|---|---|---|---|---|---|
| v1 | Thrust and gravity | 1,364 m | + 124 % | 156 m/s | + 12 % | 17.24 s | + 64 % |
| v2 | Drag | 616 m | + 0.98 % | 144 m/s | + 2.86 % | 10.40 s | - 0.86 % |
| v3 | Mass loss | 616 m | + 0.98 % | 148 m/s | + 5.71 % | 10.30 s | - 1.81 % |
| v4 | Air density | 624 m | + 2.30 % | 148 m/s | + 5.71 % | 10.41 s | - 0.76 % |
| OpenRocket | | 610 m | | 140 m/s | | 10.49 s | |

Adding drag in v2 made the biggest difference. It cut the apogee error from 124% to about 1% and brought every error under 3%, because drag slows the rocket during the whole coast and v1 ignored it. v3 and v4 are more realistic, but their max velocity error is larger. I tested this in `motor_test.m`. With the other published H242T thrust curve (243.9 N·s, 1.60 s burn), apogee is 600 m (-1.6%) and max velocity is 139 m/s (-0.7%), so the motor file explains most of the velocity error.

## Motor: AeroTech H242T

![Thrust curve](plots/thrust_curve.png)

| Value | Result |
|---|---|
| Total impulse | 253 N·s |
| Burn time | 1.34 s |
| Average thrust | 189 N |
| Peak thrust | 247 N |
| Specific impulse | 225 s |

My calculated total impulse (253.0 N·s) matches ThrustCurve.org's value for this data file exactly (0% difference). However, this data file is 9.2% higher than the motor's certified impulse (231.7 N·s), so the simulation may slightly overpredict apogee.

## Flight model v1: thrust and gravity only

![Altitude and velocity](plots/sim_v1.png)

| Result | My sim (no drag) | OpenRocket | Error |
|---|---|---|---|
| Apogee | 1,364 m | 610 m | + 124 % |
| Max velocity | 156 m/s | 140 m/s | + 12 % |
| Time to apogee | 17.24 s | 10.49 s | + 64 % |

My apogee is more than double OpenRocket's because this version has no drag. After burnout, gravity is the only force acting on my rocket, while OpenRocket also includes air resistance.

Max velocity is only 12% off because it happens about 1.2 s into the flight, before drag has had much time to act. Most of drag's effect comes during the long coast to apogee.

**Checks**
- **Hand calculation:** using impulse and energy on paper, I got an apogee of 1,344 m. The sim gave 1,364 m, a difference of about 1.5%.
- **Time step:** going from dt = 0.1 s to 0.01 s raised apogee by 80 m, because the motor only burns for 1.34 s and a 0.1 s step gives just 14 looks at the thrust curve, compared to about 134 with 0.01 s. Going down to 0.001 s changed apogee by only about 1 m, so 0.01 s is enough.

## Flight model v2: adding drag

![Altitude and velocity](plots/sim_v2.png)

| Result | My sim (with drag) | OpenRocket | Error |
|---|---|---|---|
| Apogee | 616 m | 610 m | + 0.98 % |
| Max velocity | 144 m/s | 140 m/s | + 2.86 % |
| Time to apogee | 10.40 s | 10.49 s | - 0.86 % |

The first version of the plot had no drag, but the second iteration added drag (a negative force), which decreases height gained. Most of the height is lost during the coast because, after burnout, there is only drag and gravity (negative forces) acting on the rocket. 

## Flight model v3: adding mass loss

![Altitude and velocity](plots/sim_v3.png)

| Result | v2 | v3 | OpenRocket | v3 error | 
|--------|----|----|------------|----------| 
| Apogee | 616 m | 616 m | 610 m | + 0.98 % | 
| Max velocity | 144 m/s | 148 m/s | 140 m/s | + 5.71 % | 
| Time to apogee | 10.40 s | 10.30 s | 10.49 s | - 1.81 % |

This time around, apogee stayed the same, while max velocity increased and time to apogee decreased. Apogee stayed the same because the lighter rocket gained more velocity during the burn, but that canceled out during the coast, when drag slowed the lighter rocket down faster.

## Flight model v4: adding air density

![Altitude and velocity](plots/sim_v4.png)

| Result | v3 | v4 | OpenRocket | v4 error | 
|--------|----|----|------------|----------| 
| Apogee | 616 m | 624 m | 610 m | + 2.30 % | 
| Max velocity | 148 m/s | 148 m/s | 140 m/s | + 5.71 % | 
| Time to apogee | 10.30 s | 10.41 s | 10.49 s | - 0.76 % |

Adding air density raised apogee by 8 m and time to apogee by 0.11 s, because thinner air means less drag and a longer coast. Max velocity didn't change because it happens at only about 96 m, where the air is about 1% thinner than on the ground.

## 3D flight: parachute, wind and animation

[Watch the animation](plots/flight_3d.mp4)

| Result | My sim | OpenRocket |
|---|---|---|
| Landing speed | 6.7 m/s | about 7.0 m/s |
| Total flight time | 98.8 s | about 100.8 s |

The rocket goes straight up because the model has no sideways motion before apogee. Under the parachute, the 2 m/s wind pushes it sideways, and the slow descent gives it more time to drift (about 177 m).

The way down is a straight slanted line because the fall speed and the wind speed are both almost constant.

This model leaves out pitch, yaw, and roll, so the rocket can't tilt into the wind.
