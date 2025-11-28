Drowsy Driver Detection System - Octave Toolbox
------------------------------------------------
This toolbox contains Octave-compatible .m files implementing image enhancement, segmentation,
geometric transforms, interpolation, and a simple GUI to demonstrate them.

Structure:
- main_gui.m                 : Simple GUI to load images and run modules
- module1/                   : Image enhancement and filtering
- module2/                   : Segmentation and edge detection
- module3/                   : Geometric transforms and interpolation
- utils/                     : helper functions
- samples/                   : small generated sample images (created by run_samples.m)

How to use:
1) Open Octave and navigate to this folder.
2) Run "main_gui" (type main_gui in Octave) to start the simple GUI.
3) You can also call functions directly from command line.

Notes:
- This project is written to be compatible with GNU Octave (>=4.0). 
- Some functions (edge, imshow) require the Octave image package. Install with:
  pkg install -forge image
  pkg load image
- The toolbox avoids MATLAB-only syntax and uses basic Octave methods.

