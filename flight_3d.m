% flight_3d.m: full 3D flight from launch to landing, with a parachute and wind
clear; clc; close all

rocketParams                                                   % rocket mass, diameter, OpenRocket results
[tc,Fc] = readEng('data/AeroTech_H242T_long_burn.eng');        % thrust curve: time (s), thrust (N)

g   = 9.81;                    % gravity, m/s^2
dt  = 0.01;                    % time step, s
chuteD = 0.9144;               % parachute's diameter, m
chuteCD = 0.75;                % parachute's drag coefficient
chuteA = pi*(chuteD/2)^2;      % parachute's area, m^2

t = 0;   h = 0;   v = 0;       % time (s), altitude (m), velocity (m/s)
wind = 2; x = 0;               % wind speed (m/s), sideways distance from the pad (m)
k = 1;                         % k counts which step we are on

while true
    T(k) = interp1(tc, Fc, t(k), 'linear', 0);                        % thrust right now (0 after burnout)
    m(k) = rocket.mLiftoff - (min(t(k)/tc(end), 1) * rocket.mProp);   % rocket's mass after t seconds, kg
    rho(k) = 1.225 * exp(-h(k)/8500);                                 % air density, kg/m^3
    if t(k) > tc(end) && v(k) < 0                                     % motor is done and it's falling
        D(k) = 0.5 * rho(k) * chuteCD * chuteA * v(k)*abs(v(k));      % parachute drag
    else
        D(k) = 0.5 * rho(k) * rocket.Cd * rocket.A * v(k)*abs(v(k));  % rocket drag
    end
    a(k) = (T(k) - m(k)*g - D(k)) / m(k);                             % Newton's 2nd law: a = F_net / m

    if h(k) == 0 && a(k) < 0                      % thrust can't lift it yet,
        a(k) = 0;                                 % so the pad holds it up
    end

    v(k+1) = v(k) + a(k)*dt;                      % new velocity
    h(k+1) = h(k) + v(k+1)*dt;                    % new altitude
    if t(k) > tc(end) && v(k) < 0                 % under the parachute
        x(k+1) = x(k) + wind * dt;                % drifts with the wind
    else
        x(k+1) = x(k);                            % no drift on the way up
    end
    t(k+1) = t(k) + dt;                           % new time
    k = k + 1;

    if t(k) > tc(end) && h(k) <= 0                % motor is done and rocket hit the ground
        break                                     % that means we landed
    end
end

[apogee, iApo] = max(h);
vMax = max(v);                                    % top speed, m/s
tApo = t(iApo);                                   % time at apogee, s

fprintf('Apogee:         %.0f m  (OpenRocket: %.0f m)\n', apogee, orApogee)
fprintf('Max velocity:   %.0f m/s (OpenRocket: %.0f m/s)\n', max(v), orMaxV)
fprintf('Time to apogee: %.2f s  (OpenRocket: %.2f s)\n', t(iApo), orTApo)

figure
tiledlayout(2,1)                         % 2 rows, 1 column of plots

nexttile                                 % top plot
plot(t, h, 'LineWidth', 2); grid on
hold on
plot(t(iApo), apogee, 'ro', 'MarkerFaceColor', 'r')   % mark apogee
xline(tc(end), '--', 'Burnout')                       % dashed line at burnout
ylabel('Altitude (m)')
title('full flight with parachute descent ')         

nexttile                                 % bottom plot
plot(t, v, 'LineWidth', 2); grid on
xline(tc(end), '--', 'Burnout')
xlabel('Time (s)'); ylabel('Velocity (m/s)')

exportgraphics(gcf, 'plots/flight_3d.png', 'Resolution', 200)

% 3D path
y = zeros(size(x));                       % no drift in this direction, m

figure
plot3(x, y, h, 'LineWidth', 2); grid on
hold on
plot3(x(iApo), y(iApo), h(iApo), 'ro', 'MarkerFaceColor', 'r')    % apogee
plot3(x(end), y(end), h(end), 'gs', 'MarkerFaceColor', 'g')       % landing spot
xlabel('Drift (m)'); ylabel('y (m)'); zlabel('Altitude (m)')
title('3D flight path with parachute and wind')

% animation, saved as a video
figure
view(3); grid on; hold on
xlim([0 200]); ylim([-100 100]); zlim([0 700])
xlabel('Drift (m)'); ylabel('y (m)'); zlabel('Altitude (m)')
title('L1 flight: launch to landing')

trail = animatedline('LineWidth', 2);                           % line that grows
dot   = plot3(x(1), y(1), h(1), 'ro', 'MarkerFaceColor', 'r');  % the rocket

vid = VideoWriter('plots/flight_3d.mp4', 'MPEG-4');
vid.FrameRate = 30;            % pictures per second
open(vid)

for i = 1:20:length(t)                       % every 20th step
    addpoints(trail, x(i), y(i), h(i))       % add this moment to the trail
    set(dot, 'XData', x(i), 'YData', y(i), 'ZData', h(i))   % move the dot
    drawnow                                  % update the picture
    writeVideo(vid, getframe(gcf))           % save this picture to the video
end
close(vid)
