clc;
close all;

% --- USER INPUTS ---
n = input('Enter n value for n-bit PCM system : ');
samples = input('Enter number of samples in a period : ');
nrz_type = input('Enter NRZ encoding type ("L" for Level, "M" for Mark, "S" for Space): ','s');

% --- ANALOG SIGNAL GENERATION ---
Am = 8; % amplitude
x = 0:(2*pi/samples):4*pi;
s = Am*sin(x);

figure;
subplot(6,1,1);
plot(s);
grid on;
title('Analog Signal');
ylabel('Amplitude');
xlabel('Time');

% --- SAMPLING ---
subplot(6,1,2);
stem(s,'filled');
grid on;
title('Sampled Signal');
ylabel('Amplitude');
xlabel('Time');

% --- QUANTIZATION ---
M = 2^n; % number of quantization levels
vmax = Am;
vmin = -vmax;
S = (vmax-vmin)/M; % step size
part = vmin+S:S:vmax-S; % decision boundaries
code = vmin+(S/2):S:vmax-(S/2); % quantized levels

ind_0based = round((s - vmin - S/2) / S);
ind_0based(ind_0based < 0) = 0;
ind_0based(ind_0based >= M) = M-1;
ind_1based = ind_0based + 1;
q = code(ind_1based);

subplot(6,1,3);
stem(q,'filled');
grid on;
title('Quantized Signal');
ylabel('Amplitude');
xlabel('Time');

% --- ENCODING (to bits) ---
code1 = de2bi(ind_0based, n, 'left-msb'); % matrix size [samples, n]
coded = reshape(code1', 1, []); % columnwise to a single bit stream

subplot(6,1,4);
stairs(coded,'LineWidth',1.3);
grid on;
axis([0 length(coded) -0.5 1.5]);
title('Encoded Signal (PCM bits)');
ylabel('Bits');
xlabel('Bit Index');

% --- NRZ ENCODING ---
samples_per_bit = 10; % for visualization, number of points per bit
N_bits = length(coded);

% Generate time vector for expanded NRZ signal
bit_time = repelem(coded, samples_per_bit);
time_nrz = (0:length(bit_time)-1);

% --- NRZ LOGIC ---
switch upper(nrz_type)
    case 'L' % NRZ-Level
        nrz_wave = bit_time;
        enc_title = 'NRZ-L Encoded Signal';
    case 'M' % NRZ-Mark
        mark_level = 0;
        mark_vec = zeros(1,N_bits);
        for i=1:N_bits
            if coded(i)==1
                mark_level = 1 - mark_level;
            end
            mark_vec(i) = mark_level;
        end
        nrz_wave = repelem(mark_vec, samples_per_bit);
        enc_title = 'NRZ-M Encoded Signal';
    case 'S' % NRZ-Space
        space_level = 0;
        space_vec = zeros(1,N_bits);
        for i=1:N_bits
            if coded(i)==0
                space_level = 1 - space_level;
            end
            space_vec(i) = space_level;
        end
        nrz_wave = repelem(space_vec, samples_per_bit);
        enc_title = 'NRZ-S Encoded Signal';
    otherwise
        error('Invalid NRZ type. Use "L", "M", or "S"');
end

% --- PLOT NRZ ENCODED SIGNAL ---
subplot(6,1,5);
stairs(time_nrz, nrz_wave, 'LineWidth', 1.5);
grid on;
ylim([-0.2 1.2]);
title(enc_title);
xlabel('Time');
ylabel('Level');

% --- DECODING (DEMODULATION from bits) ---
qunt = reshape(coded, n, length(coded)/n);
index = bi2de(qunt', 'left-msb');
q_demod = vmin + (S/2) + S*index;

subplot(6,1,6);
plot(q_demod,'LineWidth',1.3);
grid on;
title('Demodulated Signal');
ylabel('Amplitude');
xlabel('Sample Index');

