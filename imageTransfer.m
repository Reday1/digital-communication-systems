clc;
clear;
close all;

img = imread("Screenshot_20260803_114148.png");
if size(img,3) == 3
    img = rgb2gray(img);
end
figure;
imshow(img);
title('Original Image');

% Convert image pixels to bits
img_vector = img(:);
binaryStream = de2bi(img_vector, 8, 'left-msb');   % N x 8, row = one pixel
binaryStream = binaryStream.';                      % <-- FIX: transpose to 8 x N
binaryStream = binaryStream(:);                     % now pixel1's 8 bits, pixel2's 8 bits, ...
binaryStream = double(binaryStream);

SNR = 20;
modulation = {'BPSK','QPSK','8PSK','16QAM','64QAM'};
figure;

for k = 1:length(modulation)
    bits = binaryStream;
    switch modulation{k}
        case 'BPSK'
            M = 2;
            kbits = log2(M);
            modSig = pskmod(bits, M);
            rx = awgn(modSig, SNR, 'measured');
            rxbits = pskdemod(rx, M);

        case 'QPSK'
            M = 4;
            kbits = log2(M);
            L = floor(length(bits)/kbits)*kbits;
            bits = bits(1:L);
            bitsMat = reshape(bits, kbits, [])';
            sym = bi2de(bitsMat, 'left-msb');
            modSig = pskmod(sym, M, pi/4);
            rx = awgn(modSig, SNR, 'measured');
            demod = pskdemod(rx, M, pi/4);
            rxbits = de2bi(demod, kbits, 'left-msb')';
            rxbits = rxbits(:);

        case '8PSK'
            M = 8;
            kbits = log2(M);
            L = floor(length(bits)/kbits)*kbits;
            bits = bits(1:L);
            bitsMat = reshape(bits, kbits, [])';
            sym = bi2de(bitsMat, 'left-msb');
            modSig = pskmod(sym, M, pi/4);
            rx = awgn(modSig, SNR, 'measured');
            demod = pskdemod(rx, M, pi/4);
            rxbits = de2bi(demod, kbits, 'left-msb')';
            rxbits = rxbits(:);

        case '16QAM'
            M = 16;
            kbits = log2(M);
            L = floor(length(bits)/kbits)*kbits;
            bits = bits(1:L);
            bitsMat = reshape(bits, kbits, [])';
            sym = bi2de(bitsMat, 'left-msb');
            modSig = qammod(sym, M, 'UnitAveragePower', true);
            rx = awgn(modSig, SNR, 'measured');
            demod = qamdemod(rx, M, 'UnitAveragePower', true);
            rxbits = de2bi(demod, kbits, 'left-msb')';
            rxbits = rxbits(:);

        case '64QAM'
            M = 64;
            kbits = log2(M);
            L = floor(length(bits)/kbits)*kbits;
            bits = bits(1:L);
            bitsMat = reshape(bits, kbits, [])';
            sym = bi2de(bitsMat, 'left-msb');
            modSig = qammod(sym, M, 'UnitAveragePower', true);
            rx = awgn(modSig, SNR, 'measured');
            demod = qamdemod(rx, M, 'UnitAveragePower', true);
            rxbits = de2bi(demod, kbits, 'left-msb')';
            rxbits = rxbits(:);
    end

    binaryStream = binaryStream(:);
    rxbits = rxbits(:);

    N = min(length(binaryStream), length(rxbits));
    BER = sum(binaryStream(1:N) ~= rxbits(1:N)) / N;

    %% Reconstruct Image
    numBits = floor(length(rxbits)/8)*8;
    rxbits = rxbits(1:numBits);
    pixels = bi2de(reshape(rxbits, 8, [])', 'left-msb');   % rxbits is already per-pixel-ordered
    pixels = uint8(pixels);

    if numel(pixels) < numel(img)
        pixels(end+1:numel(img)) = 0;
    end
    pixels = pixels(1:numel(img));
    recImg = reshape(pixels, size(img));

    subplot(2,3,k);
    imshow(recImg);
    title(sprintf('%s\nBER = %.4f', modulation{k}, BER));
end