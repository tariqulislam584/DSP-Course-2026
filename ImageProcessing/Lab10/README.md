# Lab 10 — Low-Light Image Enhancement with a Pretrained SID Model

## Run the project

1. Open this folder in MATLAB with Image Processing Toolbox and Deep Learning Toolbox installed.
2. Run `lab10_sid` in the Command Window. The first run downloads the pretrained MathWorks model to MATLAB's temporary directory. Inference runs on the CPU.
3. MATLAB writes `enhanced_result.png` and `comparison.png`, then packages the source, this README, the input image and both MATLAB outputs in `Lab10_Submission.zip`. Wait for the `Submission ZIP:` message. Open the comparison and check the mean grayscale intensities printed in MATLAB.

The project includes the course example `Example_03.png`, converted from the supplied WebP image to PNG. To try your own photo, place it in the project folder as `my.jpg`. The script uses it when present.

## Method and change

The script resizes the photo to 512 × 512 and converts it to floating-point intensities in [0, 1]. It multiplies the intensities by 0.03 and adds zero-mean Gaussian noise. It then converts this simulated image to grayscale, repeats it in four channels and runs the pretrained SID network. The original model expects four packed Bayer RAW planes. Repeating grayscale follows the lab starter and provides the expected input shape, but it does not preserve the source color information.

The enhancement change is to reduce the Gaussian **noise variance from 0.002 to 0.000001**. Both runs use the same photo, darkening factor, pretrained network and seeded Gaussian noise pattern. Only the noise amplitude changes. The smaller variance reduces the noise standard deviation from about 0.0447 to 0.001 on the normalized intensity scale. This preserves more of the dark source image's structure before SID inference.

## Reading the comparison

The lower-noise output is intended to preserve features such as the sign lettering and vertical door edges. Compare both SID output panels to see whether those features are clearer in your MATLAB run. Mean grayscale intensity measures overall brightness. Use the images to judge how much scene detail is visible.

## Files for the Moodle submission

- `lab10_sid.m` — MATLAB source code
- `Example_03.png` — input image used in the run
- `enhanced_result.png` — final enhanced image
- `comparison.png` — original, simulated low light with starter noise, starter SID output, and SID output with the lower noise level
- `README.md` — method, change, and results

Upload `Lab10_Submission.zip` to Moodle. Push the five individual files listed above to GitHub and include the repository URL in your Moodle submission. Make sure your instructor can open the repository. If you use `my.jpg`, push it in place of `Example_03.png`.

[Reference model and method from MathWorks](https://la.mathworks.com/help/images/learning-to-see-in-the-dark.html)
