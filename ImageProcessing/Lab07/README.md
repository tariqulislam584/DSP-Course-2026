# DSP-Lab7
Comparing traditional filters and pretrained DnCNN for Gaussian noise removal in MATLAB using MSE, PSNR, and SSIM.
# DSP Lab 7 — Traditional vs AI Gaussian Denoising

## 1. Image and noise setup

I loaded the grayscale image `cameraman.tif` and added zero-mean
Gaussian noise with a standard deviation of 0.04. I used a fixed
random seed of 42 and applied every filter to the same noisy image.

## 2. Traditional filters

I used an adaptive 5×5 Wiener filter with the specified noise variance.
I also ran a 3×3 mean filter, a 3×3 median filter, and a Gaussian
filter with a standard deviation of 1 pixel.

## 3. AI filter

I applied MATLAB's pretrained DnCNN to the same noisy image.

## 4. Quantitative evaluation

I compared each output against the clean reference. Lower MSE and
higher PSNR and SSIM indicate a closer match to that reference.

| Method | MSE | PSNR (dB) | SSIM |
|---|---:|---:|---:|
| Noisy image | 0.0015524 | 28.090 | 0.63052 |
| Wiener | 0.00062239 | 32.059 | 0.88198 |
| DnCNN | 0.00057204 | 32.426 | 0.89481 |
| Mean | 0.0026903 | 25.702 | 0.78241 |
| Median | 0.002189 | 26.598 | 0.76563 |
| Gaussian | 0.0025437 | 25.945 | 0.81205 |

## 5. Visual observation

Both Wiener and DnCNN reduced visible grain in the sky. DnCNN achieved
the best scores on this image, with a PSNR 0.367 dB above Wiener.
The mean, median, and Gaussian outputs look smoother around some edges.
They improved SSIM over the noisy image, while their MSE increased
and PSNR decreased.

![MATLAB denoising figure and metrics for Sections 1–5](lab7_results.webp)
