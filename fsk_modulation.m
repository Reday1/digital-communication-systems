clc; close all; clear;
% --- USER INPUTS ---
b = input('Enter the Bit stream (e.g. [1 0 1 1 0 0]) : ');
n = length(b);
Fs = 1000;       % Sampling frequency (lower for visibility)
Fc1 = 10;        % Carrier frequency for bit '1'
Fc0 = 5;         % Carrier frequency for bit '0'
Tb = 1;          % Bit duration (1 second per bit for clear view)
t = 0:1/Fs:n*Tb; % Total time

% --- Generate message signal (binary for reference) ---
msg = zeros(1,length(t));
for i=1:n
    msg((i-1)*Fs*Tb+1:i*Fs*Tb) = b(i);
end

% --- FSK Modulation ---
fsk = zeros(1,length(t));
for i=1:n
    idx = (i-1)*Fs*Tb+1:i*Fs*Tb;
    if b(i) == 1
        fsk(idx) = sin(2*pi*Fc1*t(idx));  % freq for '1'
    else
        fsk(idx) = sin(2*pi*Fc0*t(idx));  % freq for '0'
    end
end

% --- PLOTS ---
subplot(4,1,1); plot(t, msg, 'LineWidth',1.5);
title('Message Signal (Binary)'); axis([0 n -0.2 1.2]); grid on;

subplot(4,1,2); plot(t, sin(2*pi*Fc1*t),'r');
title('Carrier for bit 1 (10 Hz)'); grid on;

subplot(4,1,3); plot(t, sin(2*pi*Fc0*t),'g');
title('Carrier for bit 0 (5 Hz)'); grid on;

subplot(4,1,4); plot(t, fsk,'b');
title('FSK Modulated Signal'); grid on;

% --- FSK Demodulation ---
demod_bits = zeros(1,n);
for i=1:n
    idx = (i-1)*Fs*Tb+1:i*Fs*Tb;
    x = fsk(idx);
    c1 = sum(x .* sin(2*pi*Fc1*t(idx)));  % correlation with Fc1
    c0 = sum(x .* sin(2*pi*Fc0*t(idx)));  % correlation with Fc0
    if c1 > c0
        demod_bits(i) = 1;
    else
        demod_bits(i) = 0;
    end
end

% --- Plot Demodulated Output ---
figure;
stem(0:n-1, demod_bits,'filled','LineWidth',1.5);
title('Demodulated Bit Stream');
xlabel('Bit index'); ylabel('Bit value');
axis([0 n-1 -0.2 1.2]); grid on;
