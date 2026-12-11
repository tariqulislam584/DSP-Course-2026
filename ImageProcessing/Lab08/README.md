# DSP-Lab8
DSP Lab 8 – K-means image segmentation and SqueezeNet classification in MATLAB
# DSP Lab 8 — Hybrid Traditional + AI

## 1. Load the image and network
I loaded MATLAB's `peppers.png` and the pretrained SqueezeNet model.
The top-left panel shows the original image.

## 2. Segment the image using K-means
I clustered the CIELAB `a*` and `b*` channels into two groups and kept
the cluster with the higher mean `a*` value. The top-right panel shows
the binary mask. The bottom-left panel shows the selected region
with all other pixels set to black.

## 3. Classify both inputs with SqueezeNet
I resized the original and segmented images to the network's input
size and classified both using the same model. The bottom-right
panel shows the resized segmented input.

## 4. Compare the results
SqueezeNet predicted `bell pepper` (41.72% confidence) for the original
image and incorrectly predicted `sea slug` (32.84% confidence) for the
segmented image. The mask removed the background along with parts of
several peppers, which may have changed the shape and texture cues
SqueezeNet used. The original image gave the better result on this sample.

![MATLAB Lab 8 pipeline panels and Command Window results](lab8_results.webp)
