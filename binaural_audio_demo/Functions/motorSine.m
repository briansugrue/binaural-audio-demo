function [sineOut] = motorSine(fs,A,f0,f,a)
% This function generates the sound of the car motor using sine waves and
% additive synthesis
% Adapted from Audio and Psychoacoustics Lab 1 - Frank Stevens

% f0 was integrated due to a phasing issue caused by multiplying
% a linearly defined timeVector with a time-varying frequency f0

%% Input Arguments
% fs = Sample rate 
% A = End amplitude 
% f0 = Fundamental frequency
% f = Harmonic number 
% a = Amplitudes of harmonics

%% Main Function
N = length(f0);            % Number of samples
sine_wave = zeros(N, 1);   % Initialise output with zeros

for i = 1:length(f)

    % Integrates f0 over time for a smooth accel/decel sound
    phi = 2*pi*f(i)*cumsum(f0)/fs;   
    sine_wave = sine_wave + a(i)*sin(phi);

end

% Normalisation
sineOut = A*sine_wave/max(abs(sine_wave));

end