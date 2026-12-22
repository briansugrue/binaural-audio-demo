function out_stereo = spatialiseAudio(input,fs,az,fc,norm,delay)
% This is a function to spatialise audio at specific azimuth and elevation
% angles, with an LPF and delay in seconds.
% Adapted from Audio Signals and Psychoacoustics Lab 2 - Frank Stevens

%% Input Arguments
% input = Input audio file
% fs = Sample rate
% az = Azimuth angle index
% fc = LPF cutoff frequency
% norm = Normalisation value
% delay = Delay time in secs

%% Main Function
% Load HRIRs
load("BRIR_parse.mat");

% Load audio and make mono
audio_in = audioread(input);
audio_in = audio_in(:,1);

% Spatialise audio at specific azimuth and elevation
object_L = HRIR_set_L(az,:)';
object_R = HRIR_set_R(az,:)';

% Convolution
object_L_conv = conv(object_L,audio_in);
object_R_conv = conv(object_R,audio_in);

% Apply LPF
object_lpf_L = secondOrderLPF(object_L_conv,fs,fc,0.95);
object_lpf_R = secondOrderLPF(object_R_conv,fs,fc,0.95);

% Normalise and concatenate into stereo
object_lpf_L = norm*object_lpf_L/max(abs(object_lpf_L));
object_lpf_R = norm*object_lpf_R/max(abs(object_lpf_R));
out_stereo = [object_lpf_L, object_lpf_R];

% Delay audio output
delay_samples = delay*fs;
out_stereo = [zeros(delay_samples,2);out_stereo];
end