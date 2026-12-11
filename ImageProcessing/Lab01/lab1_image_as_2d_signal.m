close all;
clear;
clc;

%% 0. Load and inspect the image
if exist('peppers.png', 'file')
    imageFile = 'peppers.png';
else
    imageFile = 'cameraman.tif';
end

inputImage = imread(imageFile);
if size(inputImage, 3) == 3
    grayImage = rgb2gray(inputImage);
else
    grayImage = inputImage;
end
gray8 = im2uint8(grayImage);

fprintf('Input file: %s\n', imageFile);
fprintf('Grayscale class: %s | Range: [%d, %d] | Size: %d x %d\n', ...
    class(gray8), min(gray8(:)), max(gray8(:)), size(gray8, 1), size(gray8, 2));

%% 1. Quantize using 8-bit, 6-bit, and 4-bit intensity levels
gray6 = uint8(4 * floor(double(gray8) / 4));
gray4 = uint8(16 * floor(double(gray8) / 16));

fprintf('Observed intensity levels (8-bit / 6-bit / 4-bit): %d / %d / %d\n', ...
    numel(unique(gray8)), numel(unique(gray6)), numel(unique(gray4)));

figure('Name', 'Lab 1 - Image and Quantization', 'Color', 'white');
tiledlayout(2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
showImage(inputImage, 'Original input');
showImage(gray8, 'Grayscale (8-bit)');

% Same crop and display range for all three quantization levels.
cropRows = 1:round(size(gray8, 1) / 2);
cropCols = 1:round(size(gray8, 2) / 2);

nexttile(4);
imshow(gray8(cropRows, cropCols));
title('8-bit crop', 'Color', 'black');
showImage(gray6(cropRows, cropCols), '6-bit crop');
showImage(gray4(cropRows, cropCols), '4-bit crop');

%% 2. Compare histograms and stretch contrast
gray = im2double(gray8);
normalized = mat2gray(gray);
stretched = imadjust(gray, [0.2 0.8], [0 1]);

figure('Name', 'Lab 1 - Histograms and Contrast', 'Color', 'white');
tiledlayout(2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
showHistogram(gray, 'Original histogram');
showHistogram(normalized, 'Normalized histogram');
showHistogram(stretched, 'Stretched histogram');
showImage(gray, 'Original grayscale');
showImage(normalized, 'Min-max normalized');
showImage(stretched, 'Contrast stretched');

%% 3. Apply nonlinear gamma correction
brightened = imadjust(gray, [0 1], [0 1], 0.6);
darkened = imadjust(gray, [0 1], [0 1], 1.6);

%% 4. Downsample and upscale with nearest-neighbor interpolation
scale = 0.1;
small = imresize(gray, scale, 'nearest', 'Antialiasing', false);
upscaled = imresize(small, size(gray), 'nearest');

fprintf('Downsampled size: %d x %d\n', size(small, 1), size(small, 2));

figure('Name', 'Lab 1 - Gamma and Sampling', 'Color', 'white');
tiledlayout(2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
showImage(gray, 'Original for gamma');
showImage(brightened, 'Gamma = 0.6');
showImage(darkened, 'Gamma = 1.6');
showImage(gray, 'Original for sampling');
showImage(small, sprintf('Downsampled: %d x %d', size(small, 1), size(small, 2)));
showImage(upscaled, 'Upscaled to original size');

%% Plot helpers
function showImage(input, label)
nexttile;
imshow(input);
title(label, 'Color', 'black');
end

function showHistogram(input, label)
ax = nexttile;
[counts, levels] = imhist(input);
bar(ax, levels, counts, 1, 'FaceColor', [0.25 0.45 0.7], ...
    'EdgeColor', 'none');
xlim(ax, [0 1]);
set(ax, 'Color', 'white', 'XColor', 'black', 'YColor', 'black');
title(ax, label, 'Color', 'black');
end