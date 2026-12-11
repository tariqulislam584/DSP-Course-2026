% Lab 9 - Classical tire stud detection
clear;
clc;
close all;

projectFolder = fileparts(mfilename('fullpath'));
summerFile = 'summer_tire.jpg';
if ~isfile(fullfile(projectFolder, summerFile))
    summerFile = 'summer_tire.png';
end
imageFiles = {'studded_tire.jpeg', summerFile};

resizeScale = 0.5;
tireThreshold = 0.77;
brightThreshold = 0.80;
minLocalContrast = 0.22;
minArea = 4;
maxArea = 120;
minCircularity = 0.60;
maxEccentricity = 0.85;
countThreshold = 10;
disk = strel('disk', 4, 0);

for i = 1:numel(imageFiles)
    inputPath = fullfile(projectFolder, imageFiles{i});
    assert(isfile(inputPath), 'Missing image: %s', imageFiles{i});
    original = imread(inputPath);
    resized = imresize(original, resizeScale);
    if size(resized, 3) == 3
        gray = im2double(rgb2gray(resized));
    else
        gray = im2double(resized);
    end

    % Keep the main dark object and fill gaps so bright studs stay inside.
    tireMask = gray < tireThreshold;
    tireMask = imclose(tireMask, disk);
    tireMask = bwareafilt(tireMask, 1, 8);
    tireMask = imfill(tireMask, 'holes');
    tireMask = imerode(tireMask, disk);

    % Use both absolute brightness and brightness relative to nearby rubber.
    localContrast = imtophat(gray, disk);
    candidates = tireMask & gray > brightThreshold & localContrast > minLocalContrast;
    candidates = imfill(candidates, 'holes') & tireMask;
    candidates = bwareaopen(candidates, minArea, 8);

    components = bwconncomp(candidates, 8);
    stats = regionprops(components, 'Area', 'Perimeter', 'Eccentricity');
    studMask = false(size(candidates));
    studCount = 0;

    for k = 1:components.NumObjects
        area = stats(k).Area;
        perimeter = stats(k).Perimeter;
        if perimeter <= 0
            continue;
        end
        circularity = 4 * pi * area / perimeter^2;
        if area >= minArea && area <= maxArea && ...
                circularity >= minCircularity && stats(k).Eccentricity <= maxEccentricity
            studMask(components.PixelIdxList{k}) = true;
            studCount = studCount + 1;
        end
    end

    label = 'NON-STUDDED TIRE';
    if studCount > countThreshold
        label = 'STUDDED TIRE';
    end
    fprintf('%s: %s | accepted candidates: %d\n', imageFiles{i}, label, studCount);

    figure('Name', imageFiles{i}, 'Color', 'white');
    subplot(1, 3, 1);
    imshow(original);
    title(imageFiles{i}, 'Interpreter', 'none', 'Color', 'black');

    subplot(1, 3, 2);
    imshow(candidates);
    title('Candidate mask', 'Color', 'black');

    subplot(1, 3, 3);
    imshow(resized);
    hold on;
    if studCount > 0
        visboundaries(studMask, 'Color', 'y', 'LineWidth', 0.7);
    end
    title(sprintf('%s (%d candidates)', label, studCount), 'Color', 'black');
end
