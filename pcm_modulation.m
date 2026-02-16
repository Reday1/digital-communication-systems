clc;
close all;
clear all;

% --- User Inputs ---
n = input('Enter n value for n-bit PCM system : ');
samples = input('Enter number of samples in a period : ');

% --- Analog Signal Generation ---
Am = 8; % message amplitude
x = 0:(2*pi/samples):4*pi;
s = Am*sin(x);
subplot(3,1,1);
plot(s);
grid on;
title('Analog Signal');
ylabel('Amplitude--->');
xlabel('Time--->');

% --- Sampling ---
subplot(3,1,2);
stem(s);
grid on;
title('Sampled Signal');
ylabel('Amplitude--->');
xlabel('Time--->');

% --- Quantization ---
M = 2^n; % number of quantization levels
vmax = Am;
vmin = -vmax;
S = (vmax-vmin)/M; % step size
part = vmin+S:S:vmax-S; % decision boundaries
code = vmin+(S/2):S:vmax-(S/2); % quantized levels

% --- Manual Quantization (Replaces quantiz function) ---
% Calculate the index for each sample by finding the nearest level
ind_0based = round((s - vmin - S/2) / S); 
% Clamp indices to be within the valid range [0, M-1]
ind_0based(ind_0based < 0) = 0;
ind_0based(ind_0based >= M) = M-1;
% For getting the quantized value 'q', we need a 1-based index for MATLAB arrays.
ind_1based = ind_0based + 1; 
q = code(ind_1based); % Look up the quantized value from the codebook
ind = ind_0based; % Use the 0-based index for binary encoding

subplot(3,1,3);
stem(q,'.');
grid on;
title('Quantized Signal');
ylabel('Amplitude--->');
xlabel('Time--->');

% --- Encoding ---
figure
code1 = de2bi(ind,'left-msb', n); % decimal to binary, MSB first
k = 1;
l1 = length(ind);
for i = 1:l1
    for j = 1:n
        coded(k) = code1(i,j);
        k = k+1;
    end
end

subplot(2,1,1);
stairs(coded); grid on;
axis([0 100 -0.5 1.5]); % Adjusted axis for better view
title('Encoded Signal');
ylabel('Amplitude');
xlabel('Bits--->');

% --- Decoding (Demodulation) ---
qunt = reshape(coded,n,length(coded)/n);
index = bi2de(qunt','left-msb'); % convert binary back to decimal
q_demod = vmin+(S/2) + S*index; % get quantized values back

subplot(2,1,2);
grid on;
plot(q_demod);
title('Demodulated Signal');
ylabel('Amplitude--->');
xlabel('Time--->');