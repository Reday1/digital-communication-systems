clc;
clear;
close all;

%% Read audio
filename = 'sample.wav';
[y_original, Fs_original] = audioread(filename);

% Convert stereo to mono if necessary
if size(y_original, 2) > 1
    y_original = mean(y_original, 2);
end

% Play original audio
sound(y_original, Fs_original);

%% Resample audio to 16 kHz
Fs = 16000;
y = resample(y_original, Fs, Fs_original);

Nsamp = length(y);
t = (0:Nsamp-1) / Fs;

%% Plot original/resampled audio in time domain
figure;

subplot(2,1,1);
plot(t, y);
title('Original Audio (Resampled to 16 kHz)');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

%% 8-bit Quantization
n = 8;
L = 2^n;

% Map [-1, 1] to [0, L-1]
y_quant = round((y + 1) * (L - 1) / 2);

% Limit values to valid range
y_quant = max(0, min(L-1, y_quant));

%% Convert quantized samples to bits
bits_tx = de2bi(y_quant, n, 'left-msb');

% Convert matrix into serial bit stream
bits_tx = reshape(bits_tx.', 1, []);

%% BPSK Modulation
SNR_dB = 10;
M = 2;

modSig = pskmod(double(bits_tx), M);

%% AWGN Channel
rx = awgn(modSig, SNR_dB, 'measured');

%% BPSK Demodulation
rxbits = pskdemod(rx, M);

rxbits = rxbits(:).';

%% BER Calculation
numErrors = sum(bits_tx ~= rxbits);
Nbits = length(bits_tx);

BER = numErrors / Nbits;

fprintf('SNR = %d dB --> BER = %.6f (%d errors out of %d bits)\n', ...
    SNR_dB, BER, numErrors, Nbits);

%% Convert received bits back to samples

% Group bits into 8-bit samples
rxbits_grouped = reshape(rxbits, n, []).';

% Convert binary to decimal
y_rx_quant = bi2de(rxbits_grouped, 'left-msb');

% Convert [0, L-1] back to [-1, 1]
y_rx = double(y_rx_quant) * 2 / (L - 1) - 1;

%% Play transmitted and received audio

sound(y, Fs);
pause(length(y)/Fs + 1);

sound(y_rx, Fs);

%% Time-domain comparison

t_rx = (0:length(y_rx)-1) / Fs;

figure;

subplot(2,1,1);
plot(t, y);
title('Transmitted Audio');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

subplot(2,1,2);
plot(t_rx, y_rx);
title(sprintf('Received Audio (SNR = %d dB)', SNR_dB));
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

%% FFT of transmitted audio

N = length(y);

Y = fft(y);

% Magnitude spectrum
Y_mag = abs(Y) / N;

% Single-sided spectrum
Y_single = Y_mag(1:floor(N/2)+1);

% Double magnitude except DC and Nyquist
if length(Y_single) > 2
    Y_single(2:end-1) = 2 * Y_single(2:end-1);
end

% Frequency axis
f = (0:floor(N/2)) * Fs / N;

%% FFT of received audio

N_rx = length(y_rx);

Y_rx = fft(y_rx);

Y_rx_mag = abs(Y_rx) / N_rx;

Y_rx_single = Y_rx_mag(1:floor(N_rx/2)+1);

if length(Y_rx_single) > 2
    Y_rx_single(2:end-1) = 2 * Y_rx_single(2:end-1);
end

f_rx = (0:floor(N_rx/2)) * Fs / N_rx;

%% Frequency-domain comparison

figure;

subplot(2,1,1);
plot(f, Y_single);
title('Original Audio Spectrum');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
xlim([0 Fs/2]);
grid on;

subplot(2,1,2);
plot(f_rx, Y_rx_single);
title(sprintf('Received Audio Spectrum (SNR = %d dB)', SNR_dB));
xlabel('Frequency (Hz)');
ylabel('Magnitude');
xlim([0 Fs/2]);
grid on;

%% Display basic information

fprintf('\n----- Audio Information -----\n');
fprintf('Original sampling frequency : %d Hz\n', Fs_original);
fprintf('Resampled sampling frequency: %d Hz\n', Fs);
fprintf('Number of samples           : %d\n', Nsamp);
fprintf('Quantization bits           : %d bits\n', n);
fprintf('Quantization levels         : %d\n', L);
fprintf('Total transmitted bits      : %d\n', Nbits);
fprintf('Channel SNR                 : %d dB\n', SNR_dB);
fprintf('BER                         : %.6f\n', BER);