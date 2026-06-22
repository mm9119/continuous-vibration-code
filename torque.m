function Tt=torque(t,q,dq,m,g,L)
theta=q(2);
Tt=25*sin(theta);
end

% % Torque
% function Tt=torque(t,q,dq,m,g,L)
% Tt=10*sin(2*pi*0.8*t);
% end

% function Tt=torque(t,q,dq,m,g,L)
% Tt=15*(t>3);
% end

% function Tt=torque(t,q,dq,m,g,L)
% Tt=5*exp(-0.3*t);
% end
% 
% function Tt=torque(t,q,dq,m,g,L)
% Tt = 0.5*randn(size(t));  

% function Tt = torque(t, q, dq, m, g, L)
%     % گشتاور رندوم با اثر وزن
%     % جمله -mg*L*sin(theta) را اینجا نیاوردم چون در K_mat لحاظ شده است
%     persistent t_phases
%     if isempty(t_phases), t_phases = rand(1,3)*2*pi; end
% 
%     % ایجاد یک اغتشاش نرم با ترکیب 3 فرکانس مختلف
%     freqs = [0.8, 2.2, 4.5];
%     amps = [5, 2, 1];
%     torque = sum(amps .* sin(2*pi*freqs*t + t_phases));
% 
%     Tt = torque + 2*randn(); % اضافه کردن نویز ضربه‌ای
% end