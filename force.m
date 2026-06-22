function Ft = force(t,q,dq)
    theta = q(2);
    theta_dot = dq(2);
    F0=0;
    Ft = F0 * theta_dot^2 * sin(theta);
end

% step input
% function Ft = force(t,q,dq)
% F0=100;
% if t>50
%     Ft=F0;
% else
%     Ft=0;
% end
% end

% function Ft =force(t, q, dq)
%     % ترکیب نویز سفید و تحریک سینوسی رندوم
% 
%     persistent f_noise
%     if isempty(f_noise), f_noise = randn(1, 100); end
% 
%     force = 20*sin(2*pi*0.5*t); % تحریک پایه 0.5 هرتز
%     noise = 0.5 * randn();               % نویز لحظه‌ای
%     Ft =force + noise;
% end