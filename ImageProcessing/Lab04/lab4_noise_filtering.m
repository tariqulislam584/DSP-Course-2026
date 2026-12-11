close all;
clear;
clc;

%% 1. Load the clean image and generate two noisy versions
rng(42, 'twister');
original = im2double(rgb2gray(imread('peppers.png')));

gaussianNoise = imnoise(original, 'gaussian', 0, 0.01);
impulseNoise = imnoise(original, 'salt & pepper', 0.05);

%% 2. Compare the original with both noisy images
figure('Name', 'Lab 4 - Noise Models', 'Color', 'white');
tiledlayout(1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');

inputs = {original, gaussianNoise, impulseNoise};
inputTitles = {'Original', 'Gaussian noise', 'Salt-and-pepper noise'};

for k = 1:numel(inputs)
    nexttile;
    imshow(inputs{k}, [0 1]);
    title(inputTitles{k}, 'Color', 'black');
end

%% 3. Apply linear filters to both noisy images
meanKernel = fspecial('average', [3 3]);
gaussianKernel = fspecial('gaussian', [3 3], 0.7);

meanGaussian = imfilter(gaussianNoise, meanKernel, 'symmetric');
meanImpulse = imfilter(impulseNoise, meanKernel, 'symmetric');

smoothGaussian = imfilter(gaussianNoise, gaussianKernel, 'symmetric');
smoothImpulse = imfilter(impulseNoise, gaussianKernel, 'symmetric');

%% 4. Apply nonlinear median filtering
medianGaussian = medfilt2(gaussianNoise, [3 3], 'symmetric');
medianImpulse = medfilt2(impulseNoise, [3 3], 'symmetric');

%% 5. Measure MSE and SNR before and after filtering
outputs = {
    gaussianNoise, meanGaussian, smoothGaussian, medianGaussian
    impulseNoise, meanImpulse, smoothImpulse, medianImpulse
    };

noiseNames = {'Gaussian', 'Salt-and-pepper'};
methodNames = {'Noisy', 'Mean', 'Gaussian filter', 'Median'};
signalPower = mean(original(:).^2);

fprintf('%-17s %-16s %12s %10s\n', 'Noise', 'Method', 'MSE', 'SNR (dB)');

for row = 1:size(outputs, 1)
    for col = 1:size(outputs, 2)
        mseValue = immse(outputs{row, col}, original);
        snrDb = 10 * log10(signalPower / mseValue);
        fprintf('%-17s %-16s %12.6f %10.2f\n', ...
            noiseNames{row}, methodNames{col}, mseValue, snrDb);
    end
end

%% 6. Display the filtering results
figure('Name', 'Lab 4 - Filter Comparison', 'Color', 'white');
tiledlayout(2, 4, 'TileSpacing', 'compact', 'Padding', 'compact');

rowNames = {'Gaussian', 'S&P'};

for row = 1:size(outputs, 1)
    for col = 1:size(outputs, 2)
        nexttile;
        imshow(outputs{row, col}, [0 1]);
        title(sprintf('%s | %s', rowNames{row}, methodNames{col}), ...
            'Color', 'black');
    end
end