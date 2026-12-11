close all;
clear;
clc;

%% 1. Load the reference image and add Gaussian noise
rng(42, 'twister');
originalImage = im2double(imread('cameraman.tif'));
noiseSigma = 0.04;
noiseVariance = noiseSigma^2;

noisyImage = imnoise(originalImage, 'gaussian', 0, noiseVariance);

%% 2. Apply the traditional filters
wienerImage = wiener2(noisyImage, [5 5], noiseVariance);
meanImage = imfilter(noisyImage, ones(3) / 9, 'symmetric');
medianImage = medfilt2(noisyImage, [3 3], 'symmetric');
gaussianImage = imgaussfilt(noisyImage, 1, 'Padding', 'symmetric');

%% 3. Apply the pretrained DnCNN filter
net = denoisingNetwork('DnCNN');
dncnnImage = denoiseImage(noisyImage, net);

%% 4. Compare image quality against the clean reference
method = {'Noisy image'; 'Wiener'; 'DnCNN'; 'Mean'; 'Median'; 'Gaussian'};
outputs = {noisyImage; wienerImage; dncnnImage; ...
    meanImage; medianImage; gaussianImage};

mseValues = zeros(numel(outputs), 1);
psnrValues = zeros(numel(outputs), 1);
ssimValues = zeros(numel(outputs), 1);

for k = 1:numel(outputs)
    filteredImage = im2double(outputs{k});
    mseValues(k) = immse(filteredImage, originalImage);
    psnrValues(k) = psnr(filteredImage, originalImage, 1);
    ssimValues(k) = ssim(filteredImage, originalImage, 'DynamicRange', 1);
end

results = table(method, mseValues, psnrValues, ssimValues, ...
    'VariableNames', {'Method', 'MSE', 'PSNR_dB', 'SSIM'});
disp(results);

%% 5. Display the images for visual comparison
figure('Name', 'Lab 7 - Gaussian Noise Denoising', 'Color', 'white');
tiledlayout(2, 4, 'TileSpacing', 'compact', 'Padding', 'compact');

nexttile;
imshow(originalImage, [0 1]);
title('Original reference', 'Color', 'black');

for k = 1:numel(outputs)
    nexttile;
    imshow(outputs{k}, [0 1]);
    title(method{k}, 'Color', 'black');
end