close all;
clear;
clc;

%% Load the sample image
if exist('peppers.png', 'file')
    inputImage = imread('peppers.png');
else
    inputImage = imread('cameraman.tif');
end

if size(inputImage, 3) == 3
    inputImage = rgb2gray(inputImage);
end

original = im2double(inputImage);
[rows, cols] = size(original);

%% 1. Compute the centered log-magnitude spectrum
spectrum = fft2(original);
centeredSpectrum = fftshift(spectrum);
logMagnitude = log1p(abs(centeredSpectrum));

showPanels('Lab 3 - Image Spectrum', ...
    {original, logMagnitude}, ...
    {'Original grayscale', 'Centered log spectrum'});

%% 2. Build the ideal and Gaussian low-pass masks
[u, v] = meshgrid(-floor(cols/2):ceil(cols/2)-1, ...
    -floor(rows/2):ceil(rows/2)-1);
radius = hypot(u, v);

cutoff = 40;
frequencySigma = 20;
idealMask = radius <= cutoff;
gaussianMask = exp(-radius.^2 / (2 * frequencySigma^2));

%% 3. Apply the low-pass masks and reconstruct the images
idealLP = real(ifft2(ifftshift(idealMask .* centeredSpectrum)));
gaussianLP = real(ifft2(ifftshift(gaussianMask .* centeredSpectrum)));

%% 4. Apply the complementary Gaussian high-pass mask
highPassMask = 1 - gaussianMask;
gaussianHP = real(ifft2(ifftshift(highPassMask .* centeredSpectrum)));

showPanels('Lab 3 - Frequency Masks and Filtered Images', ...
    {double(idealMask), gaussianMask, highPassMask, ...
    idealLP, gaussianLP, mat2gray(gaussianHP)}, ...
    {'Ideal LP mask', 'Gaussian LP mask', 'Gaussian HP mask', ...
    'Ideal LP result', 'Gaussian LP result', 'Gaussian HP result'});

%% 5. Verify the convolution theorem with a matched Gaussian kernel
kernel = fspecial('gaussian', [7 7], 1.2);

spatialResult = imfilter(original, kernel, 'circular', 'conv');

% Convert the same spatial kernel to an image-sized frequency response.
kernelResponse = psf2otf(kernel, [rows cols]);
fftResult = real(ifft2(spectrum .* kernelResponse));

difference = spatialResult - fftResult;
rmse = sqrt(mean(difference(:).^2));
maxError = max(abs(difference(:)));

fprintf('Spatial vs FFT Gaussian RMSE: %.3e\n', rmse);
fprintf('Maximum absolute difference: %.3e\n', maxError);

showPanels('Lab 3 - Convolution Theorem', ...
    {spatialResult, fftResult}, ...
    {'Spatial Gaussian', 'Matched FFT Gaussian'});

%% Display the results
function showPanels(windowName, images, labels)
figure('Name', windowName, 'NumberTitle', 'off', 'Color', 'white');
tileRows = ceil(numel(images) / 3);
tileCols = min(numel(images), 3);
tiledlayout(tileRows, tileCols, ...
    'TileSpacing', 'compact', 'Padding', 'compact');

for k = 1:numel(images)
    nexttile;
    if strcmp(labels{k}, 'Centered log spectrum')
        imshow(images{k}, []);
    else
        imshow(images{k}, [0 1]);
    end
    title(labels{k}, 'Color', 'black');
end
end