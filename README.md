# URNETA: Urine Sediment Image Analyser (MATLAB, 2015)

A MATLAB GUIDE application for counting particles in microscope images of urine sediment. It was
developed in 2015 at NETAMED as a prototype of a camera-based urine sediment analyser, supported by
the Technology Entrepreneurship Capital Support programme (Teknogirişim Sermaye Desteği) of the
Turkish Ministry of Science, Industry and Technology.

**This is an archived prototype, not a medical device.** The counting rules are simple
threshold/size heuristics tuned on a small set of images from one microscope and camera. They have
not been validated and must not be used for diagnosis.

The folder `urine sediment images/` holds 124 example microscope images (1280 × 960, 8-bit
greyscale BMP) from the original development set. They carry no patient identifiers. No patient
records or results are included.

## What it does

The user opens a folder of `*.bmp` microscope images, or captures frames from a USB microscope
camera, selects an image and presses one of four count buttons. Each count is drawn on the image and
added to a running total over all images of the sample.

| Button | Particle | Method |
|---|---|---|
| RBC | red blood cells | circular Hough transform (`imfindcircles`, radius 12–30 px, sensitivity 0.85) |
| OXL | calcium oxalate crystals | Otsu threshold, inversion, `bwareaopen(250)`, hole filling, closing (disk 30), keep objects of 2500–3500 px |
| EPC | epithelial cells | Otsu threshold, inversion, dilation/closing (disk 3), hole filling, erosion (disk 10), keep objects of 3501–15000 px |
| LPD | lipid droplets | Otsu threshold, dilation (disk 5), keep objects of 50–1000 px |

The pixel limits assume the original camera resolution (1280 × 720) and magnification; they have to
be re-tuned for any other set-up.

The totals can be saved with the patient's name and file number to `<file number>.xlsx`
(sheet `section I`). Other functions: create a new patient folder, reset all counts, start/stop the
live camera preview and save a snapshot as BMP.

## Files

| File | Role |
|---|---|
| `urnetav6x.m` | application code (callbacks and image processing) |
| `urnetav6x.fig` | GUIDE window layout |
| `gui_clock.m` | live date/time display in the window |
| `xlsAutoFitCol.m` | auto-fits the Excel columns after saving (third-party, see [notices](THIRD_PARTY_NOTICES.md)) |
| `urine sediment images/` | example images; open this folder with the "open folder" button to try the counters |

## Requirements

- MATLAB (written with R2014a) and the Image Processing Toolbox
- Image Acquisition Toolbox with the `winvideo` adaptor, for the camera functions only
- Windows with Microsoft Excel, for the Excel column auto-fit only (saving works without it)

Run `urnetav6x` from this folder. The original company logo (`logoweb.jpg`) is not included; if a
file with that name is placed next to `urnetav6x.m` it is shown in the logo panel.

## Changes from the 2015 version

The original code was cleaned before publication. Fixes that change behaviour:

- **Area filter bug.** The OXL, EPC and LPD counters kept objects with `yy > 1` instead of
  `yy > 0`, so the object with label 1 was always dropped. Counts from this version can therefore be
  one higher than those of the original program.
- **Excel export.** The file was written without an extension while the auto-fit step expected one,
  so the auto-fit failed; `.xlsx` is now added. Cancelling the dialog no longer causes an error.
- **Reset.** The camera button label was set to `Start` before it was checked, so a running preview
  was never stopped. The image list is now also cleared and disabled.
- **Capture.** Each snapshot created a new camera object without releasing the old one. The existing
  object is now reused, and cancelling the save dialog no longer causes an error.
- **Clock.** The timer is now deleted, not only stopped, when the window closes.
- The logo is optional, and the "About" text is stored as UTF-8 instead of Windows-1254.

Three identical copies each of the save, open-folder and new-folder callbacks were merged into one
function each, and the repeated area-filter and drawing code was moved into two helper functions.
The callback names used by the `.fig` file are unchanged.

## Known limitations

- `im2bw` is deprecated in recent MATLAB releases (it still works).
- Images and state are passed through global variables, as in the original GUIDE code.
- The `.fig` file stores the folder paths of the computer it was made on (GUIDE metadata). They are
  not used at run time.

## License

MIT, see [LICENSE](LICENSE). `xlsAutoFitCol.m` keeps its original terms.
