function Ft=force(t,q,dq)
theta=q(2);
theta_dot=dq(2);
Ft=100*theta_dot^2*sin(theta);
end

% step input
% function Ft=force(t,q,dq)
% F0=100;
% if t>5
%     Ft=F0;
% else
%     Ft=0;
% end
% end

% Ramp
% function Ft=force(t,q,dq)
% a=500;
% Ft=50*t;
% end

% exponential
% function Ft=force(t,q,dq)
% Ft=200*exp(0.1*t);
% end

%random
% function Ft=force(t,q,dq)
% Ft=10*randn;
% end

% function Ft =force(t, q, dq)
%     % ترکیب نویز سفید و تحریک سینوسی رندوم
% 
%     persistent f_noise
%     if isempty(f_noise), f_noise = randn(1, 100); end
% 
%     force = 10*sin(2*pi*0.5*t); % تحریک پایه 0.5 هرتز
%     noise = 0.5 * randn();               % نویز لحظه‌ای
%     Ft =force + noise;
% end