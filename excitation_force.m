function F = excitation_force(t, t_force, noise_vec)
    F_harmonic_1 = 150 * sin(2 * pi * 10 * t); 
    F_harmonic_2 = 300 * sin(2 * pi * 15.0 * t);  
    F_noise = interp1(t_force, noise_vec, t, 'linear', 0);
    F = F_harmonic_1 + F_harmonic_2 + F_noise;
end
% function F = excitation_force(t, t_force, noise_vec)
% F = 150 * sin(2 * pi * 10 * t);
% end

% impulse
% function F=excitation_force(t,t_force,noise_vec)
% F0=1000;
% if t>=2 && t<=4
%     F=F0;
% else
%     F=0;
% end
% end