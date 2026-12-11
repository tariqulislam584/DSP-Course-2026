# DSP-Lab4
Comparing mean, Gaussian, and median filters on Gaussian and salt-and-pepper noise in MATLAB using MSE and SNR.
# DSP Lab 4 — Noise and Filtering

## 1. Noise models
I converted MATLAB's `peppers.png` to grayscale and generated two noisy
versions with random seed 42. Gaussian noise used mean 0 and variance
0.01. Salt-and-pepper noise used a density of 0.05, producing scattered
black and white pixels.

![Original and the two noisy images](lab4_noise_models.webp)

## 2. Baseline quality metrics
I used the clean image as the reference. MSE measures the average
squared pixel error. SNR in dB is `10*log10(mean(original(:).^2)/MSE)`.
The unfiltered rows in the table give the baseline for each noise type.

## 3. Linear filtering
I applied a 3×3 mean filter and a 3×3 Gaussian filter with sigma 0.7
to both noisy images. The mean filter weights all neighbors equally,
while the Gaussian filter gives more weight to nearby pixels.

## 4. Nonlinear filtering
I applied a 3×3 median filter to both noisy images. It replaces each
pixel with the median intensity in its neighborhood.

## 5. Results after filtering

| Noise | Method | MSE | SNR (dB) |
|---|---|---:|---:|
| Gaussian | Unfiltered | 0.009589 | 11.51 |
| Gaussian | Mean | 0.001271 | 20.29 |
| Gaussian | Gaussian filter | 0.001840 | 18.68 |
| Gaussian | Median | 0.001836 | 18.69 |
| Salt-and-pepper | Unfiltered | 0.015765 | 9.36 |
| Salt-and-pepper | Mean | 0.002111 | 18.09 |
| Salt-and-pepper | Gaussian filter | 0.003109 | 16.41 |
| Salt-and-pepper | Median | 0.000119 | 30.59 |

For this image and these filter settings, the mean filter gave the lowest
MSE for Gaussian noise. The median filter gave the lowest MSE for
salt-and-pepper noise and removed most of the visible speckles.

![Filter comparison and MATLAB metrics](lab4_filter_results.webp)

## 6. Reflections

- **Why does the median filter work well on salt-and-pepper noise?**
  Isolated black and white pixels fall at the extremes of the sorted
  neighborhood. When most neighbors are clean, the median usually selects
  an intensity representative of the surrounding pixels.
- **Why can linear filtering blur edges?** Averaging combines pixels
  from both sides of a boundary, so an abrupt intensity change becomes
  a smoother transition.
- **How could an adaptive filter preserve detail?** Use stronger
  smoothing in flat areas and weaker smoothing near strong gradients.
  For impulse noise, apply the median selectively to pixels flagged
  as outliers relative to their neighbors.
