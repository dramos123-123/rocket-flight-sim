# rocket-flight-sim
MATLAB flight simulation of an L1 high power rocket, checked against OpenRocket.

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
| Apogee | 1,364 m | 610 m | +124% |
| Max velocity | 156 m/s | 140 m/s | +12% |
| Time to apogee | 17.24 s | 10.49 s | +64% |

The reason why apogee increased by 80m from dt=0.1 to dt=0.01 was becasue the steps got smaller. Since burnout is 1.34 seconds, hainv dt equal 0.1 only gives few chances to get styeps (14 steps) versus the 0.01 dt which gives us 1.34. This gives a more accurate area overakll hieght, which affects velocity. 

