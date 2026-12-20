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
