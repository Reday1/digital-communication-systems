clc; clear; close all;

samples = 500;
delta   = 0.1;
Am      = 8;
periods = 2;

t = linspace(0, 2*pi*periods, samples);
s = Am * sin(t);

N = length(s);
dm_bit  = zeros(1, N);
dm_out  = zeros(1, N);
dm_recon = zeros(1, N);

dm_out(1) = 0;          % fixed initialization
dm_recon(1) = dm_out(1);

% -------- Delta Modulation Encoder --------
for i = 2:N
    if s(i) >= dm_out(i-1)
        dm_bit(i) = 1;
        dm_out(i) = dm_out(i-1) + delta;
    else
        dm_bit(i) = 0;
        dm_out(i) = dm_out(i-1) - delta;
    end
end

% -------- Simple Decoder (Integrator) --------
for i = 2:N
    if dm_bit(i) == 1
        dm_recon(i) = dm_recon(i-1) + delta;
    else
        dm_recon(i) = dm_recon(i-1) - delta;
    end
end

% -------- Metrics --------
mse = mean((s - dm_recon).^2);
sqnr_db = 10*log10(mean(s.^2) / mse);

% -------- Plots --------
figure('Units','normalized','Position',[0.1 0.1 0.6 0.75]);

subplot(4,1,1);
plot(t, s, 'LineWidth', 1.3); grid on;
title('Analog Signal');

subplot(4,1,2);
stairs(t, dm_bit, 'LineWidth', 1.3); grid on; ylim([-0.2 1.2]);
title('DM Bitstream');

subplot(4,1,3);
stairs(t, dm_out, 'LineWidth', 1.3); hold on;
plot(t, s, '--r', 'LineWidth', 1.1); hold off; grid on;
title('DM Staircase Output');

subplot(4,1,4);
plot(t, dm_recon, 'LineWidth', 1.3); hold on;
plot(t, s, '--r', 'LineWidth', 1.1); hold off; grid on;
title('Reconstructed Signal');

disp(['MSE = ' num2str(mse)]);
disp(['SQNR = ' num2str(sqnr_db) ' dB']);
