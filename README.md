# Electric Car Binaural Audio Demo

A binaural (headphone) soundscape of the interior of an electric car driving through a busy town on a Sunday morning, built in MATLAB. Ten sound sources are placed around the listener in azimuth and elevation using head-related impulse responses (HRIRs), with two sources moving through the scene over time.

**Use headphones.** The effect depends on binaural rendering and does not work over loudspeakers.

[🎧 Listen to the demo: [binaural_car_scene.wav](https://github.com/user-attachments/files/36707608/binaural_car_scene.wav)]

## What it does

- **Spatialises 10 sounds** by convolving each with HRIRs from subject H19 of the [SADIE II database](https://www.york.ac.uk/sadie-project/database.html), which gives the interaural time and level cues (ITD and ILD) the ear uses to localise sound.
- **Moves two sources over time:** a cyclist who passes on the listener's left (18° → 270° azimuth) and an overhead plane (0°, 90° → 135°, 64°). Both are also low-pass filtered with a falling cutoff to suggest they are moving away.
- **Separates inside from outside the car** using a second-order low-pass filter on the exterior sounds, so the outside world sounds muffled by the cabin.
- **Synthesises the car motor** with additive synthesis, then processes it with a phaser (three cascaded all-pass filters). The motor is generated for acceleration, constant speed and deceleration phases.
- **Keeps the motor un-spatialised.** It is deliberately not convolved with HRIRs, which keeps it close to the listener and in front, as if inside the cabin.

Source placement is also used to shape the scene. For example, the two crowd recordings sit at (341°, 17°) and (45°, 0°), which gives the street a slight incline, and a church bell at (225°, 64°) with reduced level creates distance.

## Project structure

```
main_script.m        Loads audio, calls the functions below, sequences the sound events
Functions/
  spatialiseAudio.m  Places a static source at a given azimuth and elevation
  movingAudio.m      Moves a source between two azimuth/elevation positions over time
  secondOrderLPF.m   Second-order low-pass filter, processed sample by sample (real-time style)
  phaser.m           Phaser effect from three cascaded all-pass filters
  motorSine.m        Additive-synthesis motor tone
  car_motor.m        Builds the accelerating / constant-speed / decelerating motor sounds
  accel_decel.m      Ramps used by car_motor.m
Audio_Files/         Source recordings (44.1 kHz, 16-bit WAV)
BRIR_parse.mat       HRIRs used by spatialiseAudio and movingAudio
```

## How to run

1. Open MATLAB and set the project folder as the current folder.
2. Run `main_script.m`. It clears the workspace, adds `Functions/` and `Audio_Files/` to the path, and builds the scene.
3. The audio plays back and is saved as `binaural_car_scene.wav`. Comment out the `audiowrite` (line 159) to play without saving.

Requires [MATLAB version, plus any toolboxes e.g. Signal Processing Toolbox, or "base MATLAB only"].

## Design notes

- Every static source goes through one function (`spatialiseAudio`) and every moving source through another (`movingAudio`), so the position and cutoff of any sound is a single argument change.
- The low-pass filter runs sample by sample with stored filter states, which avoids writing intermediate processed files to disk.
- Using one HRIR set for nearly all sounds gives the scene a coherent spatial character.

## Limitations and future work

- Inside and outside the car are separated only by low-pass filtering. A reverb or a measured room impulse response would define the cabin space better.
- The interior is sparse. Air conditioning, steering sounds or a radio would make it more convincing.
- The two crowds are static even though the car is moving. Moving them would need many individual sources instead of two files.
- HRIRs are from a single database subject, not individualised to the listener.

## Credits and licences

- HRIRs: [SADIE II](https://www.york.ac.uk/sadie-project/database.html), University of York, subject H19.
- Audio: [Freesound](https://freesound.org/) and the [BBC Sound Effects archive](https://sound-effects.bbcrewind.co.uk/). The motor sound is synthesised. [List individual files, authors and licences.]
- Spatialisation code adapted from the Audio Signals and Psychoacoustics Lab 2 by Frank Stevens, University of York.

Created by Brian Sugrue as part of the MSc in Audio and Music Technology at the University of York. [Optional: link to the report.]
