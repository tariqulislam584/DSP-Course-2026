# DSP-Lab2
MATLAB 2D convolution and FIR filters for blurring, sharpening, edge detection, and boundary handling
# DSP Lab 2 — 2D Convolution and FIR Filters

## 1. Impulse response

I convolved a centered unit impulse with a 3×3 averaging kernel.
The output reproduced the kernel around the impulse location, with
nine coefficients of 1/9. I multiplied the response by nine for display.

## 2. Box and Gaussian low-pass filtering

I compared 3×3 and 7×7 box filters with a 7×7 Gaussian filter
(sigma 1.2 pixels) on grayscale `peppers.png`. The 7×7 box filter
blurred the pepper boundaries more visibly than the 3×3 box filter.
At these settings, the Gaussian result retained more visible detail
than the 7×7 box result.

The maximum difference between the 2D Gaussian result and two
successive 1D passes was `4.441e-16`, consistent with round-off.

![Impulse response and low-pass filter comparison](lab2_lowpass.webp)

## 3. Unsharp masking

I subtracted the Gaussian-blurred image from the original to obtain
a detail mask. Adding that mask back with gain 1.0 made the pepper
outlines more pronounced. I clipped the result to [0, 1].

## 4. Sobel and Laplacian edge responses

Sobel Gx and Gy estimate first derivatives along the two image axes.
The gradient magnitude combines both responses and highlights
boundaries in multiple directions. The Laplacian uses second
derivatives and produces a signed response around sharp transitions.

![Unsharp masking and edge responses](lab2_sharpen_edges.webp)

## 5. Convolution versus correlation

With the same 3×3 box kernel, zero padding, and output size,
`conv2` and `imfilter` in convolution mode differed by at most
`3.331e-16`. Rotating the symmetric box kernel by 180 degrees
leaves its coefficients unchanged. Rotating the antisymmetric
Sobel kernel reverses its sign, so convolution and correlation
produced opposite signed responses. Their maximum absolute
difference was `4.824`.

## 6. Boundary handling

Replicate padding repeats the nearest border pixels. Symmetric
padding mirrors pixels at the border, and circular padding wraps
pixels from the opposite side. The full images looked similar,
but the circular result showed a light band along the top of
the corner crop.

![Boundary comparison and MATLAB numerical results](lab2_boundaries.webp)

## 7. Reflections

- **Why use a Gaussian instead of a large box filter?** Gaussian
  weights taper toward the edge of the kernel and typically give
  a smoother frequency response. The abrupt edges of box weights
  produce stronger frequency sidelobes.
- **How does separability reduce cost?** A direct 7×7 filter uses
  49 kernel taps per output pixel. Two 7-tap 1D passes use about
  14 taps per pixel in total.
- **Where does padding matter?** For a centered 7×7 filter, padding
  changes only pixels within three pixels of the image boundary.
  At corners, the filter extends beyond the image in both directions.
