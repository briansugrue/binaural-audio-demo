%% PREAMBLE
% This is a spatialised sound scene depicting the interior of an electric
% car as it drives down a busy street in a town. The day is Sunday, and
% the roads are packed with pedestrians, a car and the occasional cyclist.


% The main_script is primairly used to call functions from inside the
% "Functions" folder and to load audio from the "Audio_Files" folder. It
% also sequences the audio events so they are heard in the correct order.

% The functions spatialiseAudio and movingAudio load the necessary HRIRs
% from BRIR_parse.mat 

% Adapted from Audio and Psychoacoustics Lab 2 - Frank Stevens


%% Functions
% spatialiseAudio.m - Function to spatialise audio at a desired azimuth and
% elevation angle. Used for static sound sources.

% movingAudio.m - Function to spatialise audio at a desired azimuth and
% elevation angle, and have it move to a different azimuth and elevation
% over time.

% secondOrderLPF.m - Function to process audio with a second order FIR
% lowpass filter in real-time.

% phaser.m - Function to process audio with a phaser effect. The phaser
% uses a cascade of 3 allpass filters to generate the effect.

% motorSine.m - Function to generate the sound of the car motor using
% additive synthesis.

% car_motor.m - Function to create the sounds of the car motor
% accelerating, staying at constant velocity, and decelerating.

% accel_decel.m - Function to create ramps for the acceleration and
% deceleration sounds of the "car_motor.m" function.


%% Main Script

close all;
clear;
clc;

addpath("Audio_Files\");
addpath("Functions\");


% Parameters
fs = 44100;

% Initilaise cell array for all audio signals
audioSignals = {};


%% Car horn - 135 degrees azimuth
[car_horn] = spatialiseAudio("Audio_Files\car_horn.wav",fs,24,150,0.5,5);
audioSignals{end+1} = car_horn;



%% Outdoor Chatter 1 - 341 degrees azimuth, 17 degree elevation
[chatter_1] =  spatialiseAudio("Audio_Files\outdoor_chatter_1.wav",fs,16,100,0.4,0);
audioSignals{end+1} = chatter_1;



%% Outdoor Chatter 2 - 45 degrees azimuth
[chatter_2] = spatialiseAudio("Audio_Files\outdoor_chatter_2.wav",fs,36,150,0.4,0);
audioSignals{end+1} = chatter_2;



%% Church Bell - 225 degrees azimuth, 64 degree elevation
[bell] = spatialiseAudio("Audio_Files\church_bell.wav",fs,45,90,0.2,2);
audioSignals{end+1} = bell;



%% Moving street bicycle - 18 degrees azimuth to 270 degrees azimuth
[bicycle] = movingAudio("Audio_Files\street_bicycle.wav",fs,40,49,50,100,0.4,11);
audioSignals{end+1} = bicycle;


%% Car brake pedal - 0 degrees azimuth, -90 degree elevation
[brake] = spatialiseAudio("Audio_Files\brake.wav",fs,2,1000,0.2,11.5);
audioSignals{end+1} = brake;



%% Car gas pedal - 0 degrees azimuth, -90 degree elevation
[gas_pedal] = spatialiseAudio("Audio_Files\gas_pedal.wav",fs,2,15000,0.3,1);
audioSignals{end+1} = gas_pedal;



%% Car indicator - 0 degrees, -45 degree elevation
[indicator] = spatialiseAudio("Audio_Files\indicator.wav",fs,1,15000,0.25,6);
[phase_indicator] = phaser(indicator,fs,587,0.7,0.1,0.7);
audioSignals{end+1} = phase_indicator;



%% Overhead plane - 0 az, 90 elevation to 135 az, 64 elevation
[plane] = movingAudio("Audio_Files\overhead_plane.wav",fs,5,26,300,150,0.3,14);
audioSignals{end+1} = plane;



%% Car motor sounds

% Car accels for 3 seconds, holds for 4 seconds, decels for 5 seconds
motor_1 = car_motor(30,291,fs,3,4,5);

% 1 sec pause before motor_1 trigger
motor_pause1 = zeros(1*fs,size(motor_1,2));

% 1 second pause before motor_2 trigger
motor_pause2 = zeros(1*fs,size(motor_1,2));

% Car accels 4 secs, holds 4 secs, decels 4 secs
motor_2 = car_motor(30,267,fs,3,4,3);

% Concatenate motor function calls and pauses
motor_sum = [motor_pause1;motor_1;motor_pause2;motor_2];

% Add motor_sum to audioSignals cell array
audioSignals{end+1} = motor_sum;


%% Mix all audio and write to file

% Find maximum length out of all audio in cell array
maxLength = max(cellfun(@(x) size(x,1), audioSignals));

% Initalise mix output using zeros
outMix = zeros(maxLength,size(audioSignals{1},2));

% Loop through each audio signal in cell array
for i = 1:length(audioSignals)
    len = size(audioSignals{i},1);  % Find length of current audio signal

    % Perform addition of audio signals for output mix
    outMix(1:len, :) = outMix(1:len, :) + audioSignals{i};
end

% Peak normalisation
peak_norm = max(abs(outMix), [], 'all');
if peak_norm > 1
    outMix = outMix/peak_norm;
end

% Audio output
sound(outMix,fs);