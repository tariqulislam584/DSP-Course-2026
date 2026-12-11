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

%% 1. Delta image and impulse response
delta = zeros(101, 101);
delta(51, 51) = 1;

box3 = ones(3, 3) / 9;
impulseResponse = conv2(delta, box3, 'same');
center = 47:55;

%% 2. Box and Gaussian low-pass filtering
box7 = ones(7, 7) / 49;
gaussian1D = fspecial('gaussian', [1 7], 1.2);
gaussian2D = gaussian1D.' * gaussian1D;

blurBox3 = imfilter(original, box3, 'replicate', 'conv');
blurBox7 = imfilter(original, box7, 'replicate', 'conv');
blurGaussian = imfilter(original, gaussian2D, 'replicate', 'conv');

horizontalPass = imfilter(original, gaussian1D, 'replicate', 'conv');
twoPassGaussian = imfilter(horizontalPass, gaussian1D.', 'replicate', 'conv');
separableError = max(abs(blurGaussian(:) - twoPassGaussian(:)));

showPanels('Lab 2 - Impulse and Low-pass Filters', 2, 3, ...
    {delta(center, center), 9 * impulseResponse(center, center), ...
     original, blurBox3, blurBox7, blurGaussian}, ...
    {'Unit impulse (zoom)', 'Impulse response (display x9)', ...
     'Original', 'Box 3x3', 'Box 7x7', 'Gaussian 7x7'});

%% 3. Unsharp masking
detailMask = original - blurGaussian;
gain = 1.0;
sharpened = min(max(original + gain * detailMask, 0), 1);

%% 4. Sobel and Laplacian responses
sobelY = fspecial('sobel');
sobelX = sobelY.';
gx = imfilter(original, sobelX, 'replicate', 'corr');
gy = imfilter(original, sobelY, 'replicate', 'corr');
gradientMagnitude = hypot(gx, gy);

laplacian = fspecial('laplacian', 0.2);
laplacianResponse = imfilter(original, laplacian, 'replicate', 'corr');

showPanels('Lab 2 - Sharpening and Edge Responses', 2, 4, ...
    {original, blurGaussian, mat2gray(detailMask), sharpened, ...
     mat2gray(gx), mat2gray(gy), mat2gray(gradientMagnitude), ...
     mat2gray(laplacianResponse)}, ...
    {'Original', 'Gaussian blur', 'Detail mask', 'Sharpened', ...
     'Sobel Gx', 'Sobel Gy', 'Gradient magnitude', 'Laplacian'});

%% 5. Convolution versus correlation
% Both box-filter calls use zero padding and same-size output.
convResult = conv2(original, box3, 'same');
filterResult = imfilter(original, box3, 0, 'conv', 'same');
boxError = max(abs(convResult(:) - filterResult(:)));

% Sobel changes sign under a 180-degree flip, showing the distinction.
sobelConv = imfilter(original, sobelX, 'replicate', 'conv');
sobelCorr = imfilter(original, sobelX, 'replicate', 'corr');
sobelDifference = max(abs(sobelConv(:) - sobelCorr(:)));

fprintf('Gaussian 2D vs two 1D passes, max difference: %.3e\n', separableError);
fprintf('Box conv2 vs imfilter convolution, max difference: %.3e\n', boxError);
fprintf('Sobel convolution vs correlation, max difference: %.3e\n', sobelDifference);

%% 6. Compare boundary modes with the same 7x7 box filter
replicate = blurBox7;
symmetric = imfilter(original, box7, 'symmetric', 'conv');
circular = imfilter(original, box7, 'circular', 'conv');
corner = 1:32;

showPanels('Lab 2 - Boundary Handling', 2, 3, ...
    {replicate, symmetric, circular, ...
     replicate(corner, corner), symmetric(corner, corner), ...
     circular(corner, corner)}, ...
    {'Replicate', 'Symmetric', 'Circular', ...
     'Replicate corner', 'Symmetric corner', 'Circular corner'});

%% Figure helper
function showPanels(windowName, tileRows, tileCols, images, labels)
    figure('Name', windowName, 'NumberTitle', 'off', 'Color', 'white');
    tiledlayout(tileRows, tileCols, 'TileSpacing', 'compact', 'Padding', 'compact');

    for k = 1:numel(images)
        nexttile;
        imshow(images{k}, [0 1]);
        title(labels{k}, 'Color', 'black');
    end
end