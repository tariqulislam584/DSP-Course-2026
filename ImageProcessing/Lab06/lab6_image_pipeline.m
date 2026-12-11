close all;
clear;
clc;

%% 1. Load and prepare the input image
imageFile = 'lab6_input.jpg';
scriptFolder = fileparts(mfilename('fullpath'));
inputImage = imread(fullfile(scriptFolder, imageFile));

if size(inputImage, 3) == 3
    inputImage = rgb2gray(inputImage);
end

original = im2double(inputImage);

%% 2. Reduce isolated noise with a 3-by-3 median filter
denoised = medfilt2(original, [3 3], 'symmetric');

%% 3. Stretch the contrast
contrastLimits = stretchlim(denoised, [0.01 0.99]);
enhanced = imadjust(denoised, contrastLimits, [0 1]);

%% 4. Detect edges before and after preprocessing
cannyThresholds = [0.10 0.25];
originalEdges = edge(original, 'Canny', cannyThresholds);
enhancedEdges = edge(enhanced, 'Canny', cannyThresholds);

%% 5. Apply an ideal low-pass filter in the frequency domain
spectrum = fftshift(fft2(enhanced));
[rows, cols] = size(spectrum);

% Frequency coordinates in cycles per pixel, centered at DC.
[u, v] = meshgrid((-floor(cols/2):ceil(cols/2)-1) / cols, ...
    (-floor(rows/2):ceil(rows/2)-1) / rows);
cutoff = 0.12;
lowPassMask = hypot(u, v) <= cutoff;
lowPassImage = real(ifft2(ifftshift(spectrum .* lowPassMask)));

%% 6. Display the results
figure('Name', 'Lab 6 - Integrated Image Processing', 'Color', 'white');
tiledlayout(2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');

images = {original, denoised, enhanced, ...
    originalEdges, enhancedEdges, lowPassImage};
labels = {'Original grayscale', 'Median filtered', 'Contrast enhanced', ...
    'Canny before', 'Canny after', 'FFT low-pass'};

for k = 1:numel(images)
    nexttile;
    imshow(double(images{k}), [0 1]);
    title(labels{k}, 'Color', 'black');
end