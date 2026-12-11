close all;
clear;
clc;

%% 1. Load the sample image and pretrained network
targetImage = imread('peppers.png');
net = squeezenet;
inputSize = net.Layers(1).InputSize;
fprintf('Loaded peppers.png and SqueezeNet.\n');

%% 2. Segment the image using two color clusters
rng(42);
labImage = rgb2lab(targetImage);
a = labImage(:, :, 2);
pixelLabels = imsegkmeans(im2single(labImage(:, :, 2:3)), 2);

% Keep the redder cluster. K-means cluster numbers are arbitrary.
meanA = [mean(a(pixelLabels == 1)), mean(a(pixelLabels == 2))];
[~, foregroundCluster] = max(meanA);
mask = pixelLabels == foregroundCluster;

isolatedObject = targetImage;
isolatedObject(repmat(~mask, 1, 1, 3)) = 0;

%% 3. Classify the original and segmented images with the same model
resizedOriginal = imresize(targetImage, inputSize(1:2));
resizedObject = imresize(isolatedObject, inputSize(1:2));

[originalLabel, originalScores] = classify(net, resizedOriginal);
[hybridLabel, hybridScores] = classify(net, resizedObject);

%% 4. Display and compare the results
figure('Name', 'Lab 8 - Hybrid Pipeline', 'Color', 'white');
subplot(2, 2, 1);
imshow(targetImage);
title('1. Original image', 'Color', 'black');

subplot(2, 2, 2);
imshow(mask);
title('2. K-means mask', 'Color', 'black');

subplot(2, 2, 3);
imshow(isolatedObject);
title('2. Isolated region', 'Color', 'black');

subplot(2, 2, 4);
imshow(resizedObject);
title('3. Resized SqueezeNet input', 'Color', 'black');

fprintf('\n--- Section 4: Results ---\n');
fprintf('Original image: %s | confidence: %.2f%%\n', ...
    char(originalLabel), 100 * max(originalScores));
fprintf('Segmented image: %s | confidence: %.2f%%\n', ...
    char(hybridLabel), 100 * max(hybridScores));