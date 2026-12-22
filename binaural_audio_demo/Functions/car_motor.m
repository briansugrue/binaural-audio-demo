function [motorOut] = car_motor(f_start,f_end,fs,t_accel,t_hold,t_decel)
% Uses additive synthesis to generate electric car motor sound. Can create
% sounds of car accelerating, at constant velocity and decelerating
% Adapted from Mathematics, Music and MATLAB - Frank Stevens

%% Input Arguments
% f_start = Starting frequency
% f_end = End frequency
% fs = Sample rate
% t_accel = Acceleration time in secs
% t_hold = Hold constant velocity time in secs
% t-decel = Deceleration time in secs

%% Main Function
% Ramp for car accerelation
accel_ramp = linspace(0,1,t_accel*fs);
f0_accel = f_start + (f_end - f_start)*accel_ramp;

% Hold f0 at constant frequency
f0_hold = ones(1,t_hold*fs)*f_end;

% Ramp for car deceleration
decel_ramp = linspace(1,0,t_decel*fs);
f0_decel = f_start + (f_end - f_start)*decel_ramp;

% Total changes in f0 over time
f0_total = [f0_accel,f0_hold,f0_decel]';

% Call motorSine function
motor_tone_accel = motorSine(fs,0.5,f0_total,[1 2 3 4],[1 0.4 0.2 0.1]);

% Noise to emulate air inside motor rushing
noise = 0.003*randn(length(motor_tone_accel),1);
motor_accel = motor_tone_accel + noise;


% Fade down - Car decelerating
% No fade during accel + hold stages
fade_down = [ones(length(f0_accel) + length(f0_hold),1);
linspace(1,0,length(f0_decel))'];
motor_accel = motor_accel.*fade_down;

% Call secondOrderLPF function
[motorOut] = secondOrderLPF(motor_accel,fs,90,0.95);

% Phaser effect
motorOut = phaser(motorOut,fs,493,0.5,0.2,0.8);

% Normalise motorOut
motorOut = 0.3*motorOut/max(abs(motorOut));

%% 20ms fade to prevent loud pops
pop_length = round(0.02*fs);
pop_ramp = linspace(0,1,pop_length)';

% Fade in
motorOut(1:pop_length) = motorOut(1:pop_length).*pop_ramp;

% Fade out
motorOut(end-pop_length+1:end) = ...
    motorOut(end-pop_length+1:end).*flipud(pop_ramp);

end