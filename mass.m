function [m_prime,m_prime_dot]=mass(t)
m0=100;
decay=0.5;
m_prime=m0*exp(-decay*t);
m_prime_dot=-decay*m0*exp(-decay*t);
end

%Linear Decay
% function [m_prime,m_prime_dot]=mass(t)
% m0=50;
% rate=0.5;
% m_min=5;
% m_prime=m0-rate*t;
% m_prime_dot=-rate;
% 
% if m_prime<m_min
%     m_prime=m_min;
%     m_prime_dot=0;
% end
% end

%step seperation
% function [m_prime,m_prime_dot]=mass(t)
% t_separation=5;
% if t<t_separation
%     m_prime=50;
%     m_prime_dot=0;
% else
%     m_prime=20;
%     m_prime_dot=0;
% end
% end

% harmonic
% function [m_prime,m_prime_dot]=mass(t)
% m_avg=30;
% amplitude=10;
% w=2;
% 
% m_prime=m_avg+amplitude*sin(w*t);
% m_prime_dot=amplitude*w*cos(w*t);
% end