% thrustCurve.m: plot and check the H242T thrust curve
clear; clc; close all

[t, F, header] = readEng('data/AeroTech_H242T.eng');

% Find the peak thrust and when it happens
[Fmax, iMax] = max(F);

% Plot
figure
plot(t, F, 'LineWidth', 2)
hold on
plot(t(iMax), Fmax, 'ro', 'MarkerFaceColor', 'r')   % mark the peak
text(t(iMax)+0.03, Fmax+8, sprintf('Peak: %.0f N', Fmax))
grid on
xlabel('Time (s)')
ylabel('Thrust (N)')
title('AeroTech H242T Thrust Curve')
ylim([0 Fmax*1.15])

exportgraphics(gcf, 'plots/thrust_curve.png', 'Resolution', 200)

% Motor performance numbers
I     = trapz(t, F);         % total impulse (area under the curve), N*s
tBurn = t(end);              % burn time, s
Favg  = I / tBurn;           % average thrust, N
mProp = 0.1147;              % propellant mass, kg
Isp   = I / (mProp * 9.81);  % specific impulse, s

fprintf('Total impulse:  %.1f N*s\n', I)
fprintf('Burn time:      %.2f s\n', tBurn)
fprintf('Average thrust: %.1f N\n', Favg)
fprintf('Peak thrust:    %.1f N\n', Fmax)
fprintf('Isp:            %.0f s\n', Isp)