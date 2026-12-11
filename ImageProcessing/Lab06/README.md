# DSP-Lab6
MATLAB image processing pipeline using median filtering, contrast enhancement, Canny edge detection, and FFT low-pass filtering.
# DSP Lab 6 — Integrated Image Processing

## Problem
The aim was to improve the visibility of a mug in a low-contrast image
and examine whether preprocessing made its edges easier to detect.
The input, `lab6_input.jpg`, was an AI-generated test image.

## Processing pipeline
1. I converted the input to grayscale and scaled its intensities to
   the 0–1 range.
2. I applied a 3×3 median filter. This nonlinear spatial filter replaces
   each pixel with the median of its neighborhood to suppress isolated
   intensity variations.
3. I stretched contrast using the 1st and 99th intensity percentiles
   to make the mug easier to distinguish from the background.
4. I applied Canny edge detection to the original and enhanced images
   using the same thresholds, 0.10 and 0.25. Canny uses intensity
   gradients and hysteresis thresholding to trace edges.
5. I transformed the enhanced image with the 2-D FFT, kept frequencies
   within 0.12 cycles per pixel of the center, and used the inverse
   FFT to reconstruct the low-pass result.

## Results and limitations
The median-filtered image looked similar to the original at the
displayed scale. Contrast stretching made the rim and handle more
visible. Both Canny maps picked up portions of the rim and handle,
but the outline remained incomplete at the chosen thresholds.
The FFT low-pass result retained the overall shape while smoothing
fine detail. A lower Canny threshold could recover some weak edges,
though it could also pick up more background texture. A gradual
low-pass cutoff could reduce the risk of ringing near sharp edges.

![MATLAB comparison of the six processing outputs](lab6_results.webp)
