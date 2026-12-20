% Rocket parameters (from OpenRocket)
rocket.mLiftoff = 1.496;   % kg, mass WITH motor
rocket.d        = 0.0792;  % m, body tube outer diameter
rocket.A        = pi*(rocket.d/2)^2;   % m^2, reference area
rocket.Cd       = 0.62;    % coast drag coefficient (OpenRocket range 0.59 to 0.66)
rocket.mProp    = 0.1147;  % kg, H242T propellant (from .eng header)

% OpenRocket results to compare against later
orApogee  = 610;    % m
orMaxV    = 140;    % m/s
orTApo    = 10.49;  % s
orBurnout = 1.60;   % s