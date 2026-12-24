% sim_v1.m: first flight model (thrust + gravity only, no drag)
clear; clc; close all

rocketParams                                        % rocket mass, diameter, OpenRocket results
[tc,Fc] = readEng('data/AeroTech_H242T.eng');        % thrust curve: time (s), thrust (N)

g = 9.81;                      % gravity, m/s^2
m = rocket.mLiftoff;           % mass, kg (constant for now, will add dynamic mass later)
dt = 0.01;                     % time step, s



t = 0;   h = 0;   v = 0;   % time (s), altitude (m), velocity (m/s)
k = 1;                     % k counts which step we are on