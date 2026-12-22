function moving_stereo = movingAudio(input,fs,az_start,az_end,fc1,fc2,norm,delay)
% This function spatiliases audio and uses volume ramps to create the
% illusion of movement between two azimuth angles
% Adapted from Audio Signals and Psychoacoustics Lab 2 - Frank Stevens

%% Input Arguments
% input = Input audio file
% fs = Sample rate
% az_start = Azimuth angle index at start
% az_end = Azimuth angle index at end
% fc1 = LPF cutoff frequency for start audio
% fc2 = LPF cutoff frequency for end audio
% norm = Normalisation value
% delay = Delay time in secs

%% Main Function
% Load HRIRs
load("BRIR_parse.mat");

% Load audio and make mono
audio_in = audioread(input);
audio_in = audio_in(:,1);


% Start audio
% Spatialise start audio at specific azimuth and elevation
object1_L = HRIR_set_L(az_start,:)';
object1_R = HRIR_set_R(az_start,:)';

% Convolution
object1_L_conv = conv(object1_L,audio_in);
object1_R_conv = conv(object1_R,audio_in);

% Apply LPF to start audio
object1_lpf_L = secondOrderLPF(object1_L_conv,fs,fc1,0.95);
object1_lpf_R = secondOrderLPF(object1_R_conv,fs,fc1,0.95);
object1_stereo = [object1_lpf_L, object1_lpf_R];


% End audio
% Spatialise end audio at specific azimuth and elevation
object2_L = HRIR_set_L(az_end,:)';
object2_R = HRIR_set_R(az_end,:)';

% Convolution
object2_L_conv = conv(object2_L,audio_in);
object2_R_conv = conv(object2_R,audio_in);

% Apply LPF to end audio
object2_lpf_L = secondOrderLPF(object2_L_conv,fs,fc2,0.95);
object2_lpf_R = secondOrderLPF(object2_R_conv,fs,fc2,0.95);
object2_stereo = [object2_lpf_L, object2_lpf_R];


% Create volume ramps
rampUp = 0:1/(length(object1_stereo)-1) :1;
rampUp = [rampUp' rampUp'];
rampDown = 1:-1/(length(object1_stereo)-1) :0;
rampDown = [rampDown' rampDown'];

% Apply rampUp and rampDown
object1_stereo =  object1_stereo.*rampDown; 
object2_stereo =   object2_stereo.*rampUp;


% Normalise output
moving_stereo = object1_stereo + object2_stereo;
moving_stereo = norm.*moving_stereo/max(max(abs(moving_stereo)));

% Delay audio output
delay_samples = delay*fs;
moving_stereo = [zeros(delay_samples,2);moving_stereo];
end