# DSP-Lab3
MATLAB frequency-domain filtering with fft2 and verification of the convolution theorem.
# DSP Lab 3 — Frequency-Domain Filtering with fft2

## 1. Centered magnitude spectrum

I converted MATLAB's `peppers.png` to grayscale and computed its 2-D
Fourier transform with `fft2`. I used `fftshift` to move the zero-frequency
component to the center, with low frequencies around it. The logarithmic
display compressed the magnitude range so weaker components were visible.

![Original grayscale image and centered log-magnitude spectrum](lab3_spectrum.webp)

## 2. Low-pass masks

The ideal mask passes bins within a radius of 40 from the center and
blocks bins outside that radius. The Gaussian mask uses a standard
deviation of 20 frequency bins and attenuates frequencies gradually.

## 3. Low-pass results

I multiplied the centered spectrum by each mask, restored the original
frequency ordering with `ifftshift`, and reconstructed each image with
`ifft2`. At the chosen settings, the Gaussian result looked smoother
than the ideal low-pass result.

## 4. Gaussian high-pass

I formed the high-pass mask as `1 - GaussianLowPassMask`. It suppresses
slow intensity variations, making the pepper boundaries and fine detail
more visible. I rescaled the high-pass output for display.

![Frequency masks and corresponding filtered images](lab3_filters.webp)

## 5. Spatial versus FFT Gaussian filtering

I used the same 7×7 Gaussian kernel (sigma 1.2 pixels) and circular
boundary conditions for both methods. In the frequency domain, I used
`psf2otf` to obtain the response of that same spatial kernel. The RMSE
was `1.238e-16`, and the maximum absolute difference was `5.551e-16`.
The differences are consistent with floating-point round-off, confirming
the agreement between circular convolution and frequency multiplication.

![Spatial and FFT Gaussian outputs with error measurements](lab3_convolution.webp)

## 6. Reflections

- **Why can ideal low-pass filtering cause ringing?** Its hard frequency
  cutoff produces an oscillatory spatial impulse response. Near sharp
  transitions, this can create overshoot and undershoot. The Gaussian
  mask's gradual roll-off reduces this effect.
- **What does `fftshift` change visually?** It rearranges the spectrum
  so that DC is at the center and higher frequencies are farther away.
- **When can FFT filtering be faster?** It can be advantageous for large
  kernels or when the same image FFT is reused for several filters.
  Small or separable kernels can be faster to apply directly in space.
