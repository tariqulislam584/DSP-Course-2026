# DSP-Lab1
MATLAB experiments on image quantization, contrast stretching, gamma correction, and spatial sampling.
# DSP Lab 1 — Image as a 2D Signal

## 0. Load and inspect the image

I loaded MATLAB's `peppers.png` and converted it to grayscale.
The grayscale image was 384 × 512 pixels, with class `uint8` and
observed intensities from 8 to 255.

## 1. Quantization and bit depth

I used intensity steps of 4 and 16 to simulate 6-bit and 4-bit
quantization on the same display scale. The 8-bit, 6-bit, and
4-bit images contained 248, 62, and 16 distinct levels, respectively.
The 6-bit crop looked close to the 8-bit crop, while the 4-bit crop
showed visible posterization in the dark background. With fewer
available levels, smooth intensity changes become discrete steps.

![Original image and bit-depth comparison](lab1_quantization.webp)

## 2. Histogram and contrast stretching

Min-max normalization mapped the observed minimum and maximum
to 0 and 1. The visual change was small because the original range
already covered most of the available scale.

Contrast stretching mapped the normalized input interval [0.2, 0.8]
linearly to [0, 1] and clipped values outside that interval. The
peppers stood out more strongly against the background. The large
spike at zero shows that many dark pixels were mapped to black,
which also reduced detail in the deepest shadows.

![Histograms and corresponding images](lab1_contrast.webp)

## 3. Gamma correction

Gamma correction applied a nonlinear power-law mapping to normalized
intensities. Gamma 0.6 brightened the midtones, while gamma 1.6 darkened
them.

## 4. Sampling and aliasing

I downsampled the image from 384 × 512 to 39 × 52 using nearest-neighbor
sampling with antialiasing disabled. Upscaling with nearest-neighbor
interpolation produced visible pixel blocks and did not recover the
lost fine detail.

Downsampling lowers the Nyquist limit to half the new spatial sampling
rate along each axis. Without low-pass filtering before downsampling,
frequencies above that limit can fold into lower frequencies and
produce false patterns. The visible blocks come from nearest-neighbor
enlargement, which repeats the retained samples.

![Gamma correction and sampling comparison](lab1_gamma_sampling.webp)
