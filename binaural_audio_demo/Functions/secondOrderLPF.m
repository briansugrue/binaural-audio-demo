function [lpf_out] = secondOrderLPF(x,fs,fc,r)
% Real-time 2nd order biquad lowpass filter using poles and zeros
% Adapted from: DAFX 2nd edition by Udo Zolzer, and Lecture 15: Digital 
% Filtering II slides - Frank Stevens

%% Input Arguments
% x = Input signal
% fs = Sample rate
% fc = Filter cutoff frequency
% r = Pole radius

%% Main Function
% Parameters
theta = 2*pi*(fc/fs);

% Biquad co-efficients
b = [1 2 1];                   % Numerator
a = [1 -2*r*cos(theta) r^2];   % Denominator


% Filter states
% Needed to make LPF work in real-time
lpf_out = zeros(size(x));      % Initiliase zeros vector
x1 = 0; x2 = 0;                % Past input samples
y1 = 0; y2 = 0;                % Past output samples

% Real-time filter loop
for n = 1:length(x)
    xn = x(n);
    
    % Filter difference equation
    yn = b(1)*xn + b(2)*x1 + b(3)*x2 ...
       - a(2)*y1 - a(3)*y2;

    lpf_out(n) = yn;

    % Change filter states
    x2 = x1;
    x1 = xn;
    y2 = y1;
    y1 = yn;
end
end