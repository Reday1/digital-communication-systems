clc; clear; close all;

%% Step 1: Signal Ingestion
% Check for common extensions and load your custom audio file
if exist('sample.wav', 'file')
    audio_file = 'sample.wav';
elseif exist('sample.mp3', 'file')
    audio_file = 'sample.mp3';
else
    audio_file = 'sample'; 
end

[voice, Fs_orig] = audioread(audio_file);

% Convert to mono if stereo
if size(voice, 2) > 1
    voice = mean(voice, 2);   
end

% Enforce 8 kHz Sampling Frequency
Fs = 8000; 
if Fs_orig ~= Fs
    voice = resample(voice, Fs, Fs_orig);
end

% Normalize amplitude within [-1, 1]
voice = voice / max(abs(voice)); 
fprintf('Successfully loaded and normalized: %s (Fs = %d Hz)\n', audio_file, Fs);

%% Step 2: PCM Digitization (8-bit)
nBits = 8; 

% Quantize to 256 discrete levels (0 to 255)
q_levels = round(((voice + 1) / 2) * ((2^nBits) - 1));

% Convert integers to binary matrix and flatten to serial bitstream
bin_matrix = de2bi(q_levels, nBits, 'left-msb')';
txBits = double(bin_matrix(:));



%% Step 3: QPSK Modulation
% Map bits into complex QPSK symbols
modSig = pskmod(txBits, 4, 'InputType', 'bit'); 

%% Step 4: Multipath Rayleigh Channel & AWGN Impairments
SNR_dB = 25; 
SNR_linear = 10^(SNR_dB / 10);

% Form a 3-tap multipath channel with Rayleigh distributed amplitudes
% Using an exponential decay power profile for realistic multipath delay spread
taps = 3; 
h = (randn(taps, 1) + 1i * randn(taps, 1)) / sqrt(2); 
power_profile = [1; 0.5; 0.1]; 
h = h .* power_profile;
h = h / norm(h); % Normalize channel energy

% Convolve symbols with channel taps to induce ISI
fadedSig = conv(modSig, h);

% Add AWGN at 25 dB SNR
rxSig = awgn(fadedSig, SNR_dB, 'measured'); 

%% Step 5: Frequency-Domain MMSE Equalization
N_fft = length(rxSig);

% Compute channel frequency response H[k] using FFT
H_fft = fft(h, N_fft);
R_fft = fft(rxSig, N_fft);

% Calculate MMSE transfer function weights
% W_MMSE[k] = H*[k] / (|H[k]|^2 + 1/SNR)
W_MMSE = conj(H_fft) ./ ((abs(H_fft).^2) + (1 / SNR_linear));

% Filter the noisy received signal in the frequency domain
Eq_fft = W_MMSE .* R_fft;

% Convert back to time domain and truncate convolution tail
eqSig = ifft(Eq_fft, N_fft);
eqSig = eqSig(1:length(modSig)); 

% Extract unequalized signal for comparison (truncating tail)
uneqSig = rxSig(1:length(modSig));

%% Step 6: Demodulation & Recovery
% Demodulate symbols back into bits
rxBits_eq = pskdemod(eqSig, 4, 'OutputType', 'bit');
rxBits_uneq = pskdemod(uneqSig, 4, 'OutputType', 'bit');

% Compute Bit Error Rates
BER_eq = sum(txBits ~= rxBits_eq) / length(txBits);
BER_uneq = sum(txBits ~= rxBits_uneq) / length(txBits);

% Reconstruct PCM bytes & Convert to time-domain audio
rxBits_mat = reshape(rxBits_eq, nBits, [])';
rx_q_levels = bi2de(rxBits_mat, 'left-msb');

% Reconstruct analog signal back to [-1, 1] range
v_rec = ((double(rx_q_levels) / ((2^nBits) - 1)) * 2) - 1;

%% Step 7: Visual Observations & Results
N = length(voice);
t_orig = (0:N-1) / Fs;

% --- Figure 1: Waveforms ---
figure('Name', 'Waveform Quality Analysis', 'Position', [100, 100, 800, 600]);

subplot(3, 1, 1);
plot(t_orig, voice, 'b');
title('1. Original Speech Signal');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

% Reconstruct unequalized audio for plotting distortion
uneqBits_mat = reshape(rxBits_uneq, nBits, [])';
uneq_q_levels = bi2de(uneqBits_mat, 'left-msb');
v_uneq = ((double(uneq_q_levels) / ((2^nBits) - 1)) * 2) - 1;

subplot(3, 1, 2);
plot(t_orig, v_uneq, 'r');
title(sprintf('2. Distorted Audio (Before MMSE) | BER = %.4f%%', BER_uneq * 100));
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

subplot(3, 1, 3);
plot(t_orig, v_rec, 'm');
title(sprintf('3. Recovered Audio (After MMSE) | BER = %.4f%%', BER_eq * 100));
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

% --- Figure 2: Constellation Scatter Plots ---
figure('Name', 'QPSK Constellation Analysis', 'Position', [150, 150, 900, 400]);

subplot(1, 2, 1);
plot(uneqSig, 'r.');
title('Received Scatter (Fading + ISI)');
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)'); grid on;
axis([-3 3 -3 3]);

subplot(1, 2, 2);
plot(eqSig, 'b.');
title('Recovered Scatter (Post-MMSE)');
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)'); grid on;
axis([-3 3 -3 3]);

%% Step 8: Print Output Summary
fprintf('\n=========================================================\n');
fprintf('                 TRANSMISSION SUMMARY                    \n');
fprintf('=========================================================\n');
fprintf('Channel Model                  : 3-Tap Rayleigh Multipath\n');
fprintf('SNR                            : %d dB\n', SNR_dB);
fprintf('BER (Without Equalization)     : %.4f%%\n', BER_uneq * 100);
fprintf('BER (With MMSE Equalization)   : %.4f%%\n', BER_eq * 100);
fprintf('=========================================================\n\n');

%% Step 9: Play Reconstructed Audio
disp('Playing reconstructed audio output (Equalized)...');
sound(v_rec, Fs);