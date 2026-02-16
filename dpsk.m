clc; clear; close all;

% --- Parameters ---
bit_stream = [1 0 1 1 0 0 1 1 0 1 0 1 0 0 1 1];  % Longer input bit stream
num_bits = length(bit_stream);

% --- DPSK Modulation (Differential Encoding using XOR) ---
dpsk_modulated = zeros(1, num_bits);
prev_bit = 0; % initial reference bit
for i = 1:num_bits
    dpsk_modulated(i) = xor(bit_stream(i), prev_bit);
    prev_bit = dpsk_modulated(i);
end

% --- DPSK Demodulation (Differential Decoding) ---
dpsk_demodulated = zeros(1, num_bits);
prev_bit = 0; % initial reference bit
for i = 1:num_bits
    dpsk_demodulated(i) = xor(dpsk_modulated(i), prev_bit);
    prev_bit = dpsk_modulated(i);
end

% --- Plotting ---
figure;
subplot(3,1,1);
stairs(bit_stream, 'LineWidth', 1.5);
title('Original Bit Stream');
ylim([-0.2 1.2]);
grid on;

subplot(3,1,2);
stairs(dpsk_modulated, 'LineWidth', 1.5);
title('DPSK Modulated (Differentially Encoded) Bits');
ylim([-0.2 1.2]);
grid on;

subplot(3,1,3);
stairs(dpsk_demodulated, 'LineWidth', 1.5);
title('DPSK Demodulated (Differentially Decoded) Bits');
ylim([-0.2 1.2]);
grid on;

% --- Display results ---
disp('Original Bits:   '), disp(bit_stream)
disp('Modulated Bits:  '), disp(dpsk_modulated)
disp('Demodulated Bits:'), disp(dpsk_demodulated)
