%% Lab 10 — Low-Light Image Enhancement with a Pretrained SID Model
clear;
clc;
close all;

%% Read the input photo
scriptName = mfilename;
projectDir = fileparts(mfilename('fullpath'));
inputFile = fullfile(projectDir, 'my.jpg');
if ~isfile(inputFile)
    inputFile = fullfile(projectDir, 'Example_03.png');
end
assert(isfile(inputFile), ...
    'Put my.jpg or the Moodle file Example_03.png beside lab10_sid.m.');

[photo, colorMap] = imread(inputFile);
if ~isempty(colorMap)
    photo = ind2rgb(photo, colorMap);
elseif ismatrix(photo)
    photo = repmat(photo, 1, 1, 3);
end
assert(size(photo, 3) == 3, 'Use an RGB or grayscale JPG or PNG.');
original = im2single(imresize(photo, [512 512]));

%% Download and load the pretrained MathWorks network
modelDir = fullfile(tempdir, 'Sony2025');
if ~isfolder(modelDir)
    mkdir(modelDir);
end
modelFile = fullfile(modelDir, 'trainedLowLightCameraPipelineNet.mat');
if ~isfile(modelFile)
    zipName = 'trainedLowLightCameraPipelineDlnetwork.zip';
    modelURL = ['https://ssd.mathworks.com/supportfiles/vision/data/' zipName];
    zipFile = fullfile(modelDir, zipName);
    fprintf('Downloading the pretrained SID network...\n');
    websave(zipFile, modelURL, weboptions('Timeout', 120));
    unzip(zipFile, modelDir);
end
model = load(modelFile, 'netTrained');

%% Compare the starter noise level with a lower noise level
rng(10, 'twister');
darkFactor = 0.03;
starterVariance = 0.002;
reducedVariance = 0.000001;

% Generate one Gaussian noise field so both runs use the same noise pattern.
uniformSamples = rand(size(original));
standardNoise = sqrt(2) * erfinv(2 * uniformSamples - 1);
dark = original * darkFactor;
darkNoisy = min(max(dark + single(sqrt(starterVariance) * standardNoise), 0), 1);
darkLessNoisy = min(max(dark + single(sqrt(reducedVariance) * standardNoise), 0), 1);

baseline = enhanceWithSID(model.netTrained, darkNoisy);
enhanced = enhanceWithSID(model.netTrained, darkLessNoisy);

%% Save the enhanced image and a comparison figure
imwrite(im2uint8(enhanced), fullfile(projectDir, 'enhanced_result.png'));
comparison = figure('Color', 'white', 'Name', 'Lab 10 SID Comparison', ...
    'Position', [100 100 900 820]);
tiles = tiledlayout(comparison, 2, 2, ...
    'TileSpacing', 'compact', 'Padding', 'compact');
showImage(tiles, original, 'Original photo (resized)');
showImage(tiles, darkNoisy, 'Simulated low light + noise');
showImage(tiles, baseline, 'SID output with starter noise');
showImage(tiles, enhanced, 'SID output with reduced noise');
exportgraphics(tiles, fullfile(projectDir, 'comparison.png'), 'Resolution', 150);

baselineGray = rgb2gray(baseline);
enhancedGray = rgb2gray(enhanced);
fprintf('Input photo: %s\n', inputFile);
fprintf('Enhanced output: %d x %d pixels\n', size(enhanced, 2), size(enhanced, 1));
fprintf('Mean grayscale intensity [0, 1]: %.4f (starter) -> %.4f (reduced noise)\n', ...
    mean(baselineGray(:)), mean(enhancedGray(:)));
%% Package the files from this successful MATLAB run
[~, inputName, inputExtension] = fileparts(inputFile);
submissionFiles = {[scriptName '.m'], 'README.md', ...
    [inputName inputExtension], 'enhanced_result.png', 'comparison.png'};
submissionZip = fullfile(projectDir, 'Lab10_Submission.zip');
temporaryZip = [tempname(projectDir) '.zip'];
zip(temporaryZip, submissionFiles, projectDir);
[archiveMoved, archiveMessage] = movefile(temporaryZip, submissionZip, 'f');
assert(archiveMoved, 'Could not save submission ZIP: %s', archiveMessage);
fprintf('Submission ZIP: %s\n', submissionZip);

function imageOutput = enhanceWithSID(net, imageInput)
    % Follow the starter by repeating grayscale in four input channels.
    gray = rgb2gray(imageInput);
    networkInput = dlarray(repmat(gray, 1, 1, 4), 'SSCB');
    prediction = extractdata(predict(net, networkInput));
    prediction = prediction(:, :, :, 1);
    assert(size(prediction, 3) == 3 && all(isfinite(prediction(:))), ...
        'The network must return a finite RGB image.');
    imageOutput = min(max(prediction, 0), 1);
end

function showImage(tiles, imageData, label)
    ax = nexttile(tiles);
    imshow(imageData, 'Parent', ax);
    title(ax, label);
end
