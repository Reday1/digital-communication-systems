clc; close all; clear;
% --- USER INPUTS ---
b = input('Enter the Bit stream (e.g. [1 0 1 1 0 0]) : ');
n = length(b);
Fs = 8000;       % Sampling frequency
Fc = 10;        % Carrier frequency
Tb = 1;          % Bit duration
t = 0:1/Fs:n*Tb; % Total time

% --- Generate message signal ---
msg = zeros(1,length(t));
for i=1:n
    msg((i-1)*Fs*Tb+1:i*Fs*Tb) = b(i);
end

% --- Carrier signal ---
carrier = sin(2*pi*Fc*t);


% --- ASK Modulation ---
ASK = msg .* carrier;

% --- PLOTS ---
subplot(4,1,1); plot(t, msg); title('Message Signal (Binary)'); axis([0 n -0.2 1.2]); grid on;
subplot(4,1,2); plot(t, carrier); title('Carrier Signal'); grid on;
subplot(4,1,3); plot(t, ASK); title('ASK Signal'); grid on;

% --- ASK Demodulation ---
ASK_demod = ASK .* carrier;
ASK_filtered = lowpass(ASK_demod, Fc/2, Fs); % Simple LPF
demod_bits = ASK_filtered > 0.3;
subplot(4,1,4); plot(t, demod_bits); title('Demodulated Bits'); axis([0 n -0.2 1.2]); grid on;
