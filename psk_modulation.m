clc; close all; clear;

% --- Parameters ---
bit_stream = [1 0 1 1 0];   % Example bits
num_bits   = length(bit_stream);

Fs = 200;        % Sampling frequency (Hz)
Fc = 5;          % Carrier frequency (Hz)
Tb = 0.5;        % Bit duration (s)
N  = Fs*Tb;      % Samples per bit
t  = (0:(num_bits*N-1))/Fs; % Time vector

% --- NRZ encoding (1 -> +1, 0 -> -1) ---
nrz_wave = repelem(2*bit_stream-1, N);

% --- Carrier ---
carrier = cos(2*pi*Fc*t);

% --- BPSK modulation ---
bpsk_signal = nrz_wave .* carrier;

% --- Demodulation ---
bp_demod    = bpsk_signal .* carrier; 
bp_filtered = lowpass(bp_demod, Fc/2, Fs);

% --- Bit recovery ---
recovered_bits = zeros(1, num_bits);
for i = 1:num_bits
    idx = (i-1)*N+1 : i*N;
    mean_val = mean(bp_filtered(idx));
    recovered_bits(i) = mean_val > 0;
end

% --- Plots ---
subplot(4,1,1);
stairs(repelem(bit_stream,N), 'LineWidth',1.5);
title('Original Bit Stream'); ylim([-0.2 1.2]); grid on;

subplot(4,1,2);
plot(t, nrz_wave,'LineWidth',1.5);
title('NRZ Waveform'); ylim([-1.2 1.2]); grid on;

subplot(4,1,3);
plot(t, bpsk_signal,'LineWidth',1.2);
title('BPSK Modulated Signal'); grid on;

subplot(4,1,4);
stairs(repelem(recovered_bits,N),'LineWidth',1.5);
title('Demodulated Bit Stream'); ylim([-0.2 1.2]); grid on;

% --- Display results ---
disp('Original Bits:   '), disp(bit_stream)
disp('Recovered Bits:  '), disp(recovered_bits)
