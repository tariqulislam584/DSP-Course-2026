# DSP-Lab5
MATLAB comparison of edge detectors, Otsu thresholding, and connected-region labeling.
# DSP Lab 5 — Edge Detection and Segmentation

## 1. Sobel and Prewitt
I converted MATLAB's `peppers.png` to grayscale and applied Sobel and
Prewitt. Both estimate first-order intensity gradients. Abrupt intensity
changes at object boundaries contribute high spatial frequencies. The two
edge maps looked similar, with gaps along some pepper outlines.

## 2. Canny
I used low and high thresholds of 0.05 and 0.20. Canny produced thin,
more continuous outlines in this run. Gaussian smoothing reduces noise,
non-maximum suppression thins the edges, and hysteresis keeps weak
edge pixels connected to strong ones. These steps helped preserve
outlines that appeared fragmented in the Sobel and Prewitt maps.

## 3. Laplacian of Gaussian
LoG detects zero crossings of the Laplacian after Gaussian smoothing.
It detected more fine detail inside the peppers, making its map denser.

![Sobel, Prewitt, Canny, and LoG edge maps](lab5_edges.webp)

## 4. Otsu segmentation
I applied Otsu thresholding to the grayscale image. Otsu uses the
intensity histogram to choose the threshold that maximizes between-class
variance. The threshold was 0.3961, and pixels above it became foreground.

## 5. Connected-region labeling
Using 8-connectivity, MATLAB found 89 connected foreground regions.
The colored panel shows these regions. A region can include parts of
multiple objects, and a single object can split into several regions.

![Grayscale input, Otsu mask, and labeled regions](lab5_segmentation.webp)
