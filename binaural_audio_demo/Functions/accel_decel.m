function [ramp_out] = accel_decel(vel,t,fs)
% This function creates ramps for theacceleration and deceleration sounds 
% of the car

%% Input Arguments
% vel = velocity
% t = time in seconds
% fs = sample rate

%% Main Function
if vel == 1
    accel_ramp = linspace(0,25,t*fs);
    [ramp_out] = 40 + 25*accel_ramp;

elseif vel == 0 
    decel_ramp = linspace(0,25,t*fs);
    [ramp_out] = 40 + 25*decel_ramp;

end

