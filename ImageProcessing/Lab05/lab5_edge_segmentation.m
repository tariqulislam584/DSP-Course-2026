close all;
clear;
clc;

%% Load the sample image as grayscale
original = im2double(rgb2gray(imread('peppers.png')));

%% 1. Gradient-based edge detection
sobelEdges = edge(original, 'Sobel');
prewittEdges = edge(original, 'Prewitt');

%% 2. Canny edge detection
cannyEdges = edge(original, 'Canny', [0.05 0.20]);

%% 3. Laplacian of Gaussian edge detection
logEdges = edge(original, 'log');

%% 4. Otsu segmentation of the grayscale image
threshold = graythresh(original);
binaryMask = imbinarize(original, threshold);

%% 5. Label connected foreground regions
[labels, regionCount] = bwlabel(binaryMask, 8);
coloredRegions = label2rgb(labels, 'jet', 'k');

fprintf('Otsu threshold: %.4f\n', threshold);
fprintf('Connected foreground regions (8-connectivity): %d\n', regionCount);

%% Show the results for Sections 1–3
figure('Name', 'Lab 5 - Edge Detectors', 'Color', 'white');
tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

edgeMaps = {sobelEdges, prewittEdges, cannyEdges, logEdges};
edgeTitles = {'1. Sobel', '1. Prewitt', '2. Canny', '3. LoG'};

for k = 1:numel(edgeMaps)
    nexttile;
    imshow(edgeMaps{k});
    title(edgeTitles{k}, 'Color', 'black');
end

%% Show the results for Sections 4–5
figure('Name', 'Lab 5 - Segmentation and Labeling', 'Color', 'white');
tiledlayout(1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');

nexttile;
imshow(original);
title('4. Grayscale input', 'Color', 'black');

nexttile;
imshow(binaryMask);
title(sprintf('4. Otsu mask (T = %.4f)', threshold), 'Color', 'black');

nexttile;
imshow(coloredRegions);
title(sprintf('5. Labeled regions (%d)', regionCount), 'Color', 'black');