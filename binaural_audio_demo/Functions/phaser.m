function [phaser_out] = phaser(x,fs,f,depth,feedback,mix)
% A phaser effect using 3 time-varying all-pass filters
% Adapted from DAFX 2nd Edition - Udo Zolzer

%% Input Arguments
% x = input signal
% fs = sample rate
% f = LFO frequency
% depth = LFO modulation depth
% mix = wet/dry balance

%% Main Function
% Zero pad input
phaser_out = zeros(length(x),1);

% LFO - From 0 to 1
time = (0:length(x)-1)'/fs;
lfo = (1 + sin(2*pi*f*time))/2;

% Map LFO to allpass coefficient (0.1 to 0.95)
d = 0.1 + 0.85 * depth * lfo;

% Filter state variables
z1 = 0; z2 = 0; z3 = 0;

% Real-time allpass filter loop
for n = 1:length(x)
    
    % Input signal and feedback
    w = x(n) + feedback * phaser_out(max(1, n-1));
    
    % First allpass filter
    out1 = -d(n) * w + z1;
    z1 = w + d(n) * out1;
    
    % Second allpass filter
    out2 = -d(n) * out1 + z2;
    z2 = out1 + d(n) * out2;
    
    % Third allpass filter
    out3 = -d(n) * out2 + z3;
    z3 = out2 + d(n) * out3;
    
    % Mix dry and wet signals
    phaser_out(n) = (1 - mix) * x(n) + mix * out3;
end
end
