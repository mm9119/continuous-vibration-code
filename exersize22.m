function exersize22()
clc; clear; close all;

% --- پارامترهای سیستم ---
M = 1000;    % Kg
m = 15;      % Kg
c = 3;       % Ns/m
ct = 1.5;    % Nms/rad
L = 4;       % m
IG = (1/12)*m*(L^2);
k = 20;      % N/m
kt = 5;      % Nm/rad
g = 9.81;    % m/s^2
dt = 0.001;  % s

tspan = (0:dt:100);
initial_condition = [0, 0, 10, 0];  

% =========================================================================
% تولید نویز سفید گاوسی (WGN) و فازهای رندوم قبل از ورود به ode45
% تابع wgn(m, n, power) ماتریسی به ابعاد m*n با قدرت power (بر حسب dBW) تولید می‌کند.

% تولید نویز برای نیرو و گشتاور (قدرت 0 دسی‌بل‌وات فرض شده و با ضریب تنظیم می‌شود)
F_noise_array = 0.5 * wgn(1, length(tspan), 0); 
T_noise_array = 2.0 * wgn(1, length(tspan), 0); 

% تولید فازهای تصادفی برای گشتاور (جایگزین متغیر persistent)
t_phases = rand(1,3) * 2 * pi;
% =========================================================================

opts = odeset('RelTol',1e-6,'AbsTol',1e-8);
% آرایه‌های نویز و فاز به تابع system_dynamics پاس داده می‌شوند
[t,y] = ode45(@(t,y)system_dynamics(t,y,M,m,c,ct,IG,L,k,kt,g, tspan, F_noise_array, T_noise_array, t_phases), tspan, initial_condition, opts);

% استخراج پاسخ‌ها
x = y(:,1);
x_dot = y(:,2);
theta = y(:,3);
theta_dot = y(:,4);

% --- محاسبات FFT ---
Fs = 1/dt;               
L_sig = length(t);       
Nfft = L_sig;            
freqs = Fs*(0:floor(Nfft/2))/Nfft; 

X_fft = fft(x);
X_fft = X_fft(1:floor(Nfft/2)+1);

TH_fft = fft(theta);
TH_fft = TH_fft(1:floor(Nfft/2)+1);

% --- رسم 6 نمودار ---
figure('Position', [100, 100, 1000, 800]);

subplot(3,2,1);
plot(t, x, 'b', 'LineWidth', 1.2);
xlabel('t (s)'); ylabel('x (m)'); title('Displacement x'); grid on;

subplot(3,2,3);
plot(t, x_dot, 'b', 'LineWidth', 1.2);
xlabel('t (s)'); ylabel('v (m/s)'); title('Velocity x\_dot'); grid on;

subplot(3,2,2);
plot(t, theta, 'r', 'LineWidth', 1.2);
xlabel('t (s)'); ylabel('\theta'); title('Angle \theta'); grid on;

subplot(3,2,4);
plot(t, theta_dot, 'r', 'LineWidth', 1.2);
xlabel('t (s)'); ylabel('\theta\_dot'); title('Angular Velocity \theta\_dot'); grid on;

subplot(3,2,5);
plot(freqs, abs(X_fft)/L_sig, 'b', 'LineWidth', 1.2);
xlabel('Frequency (Hz)'); ylabel('|X(f)|'); title('FFT of x(t)');
xlim([0 5]); grid on;

subplot(3,2,6);
plot(freqs, abs(TH_fft)/L_sig, 'r', 'LineWidth', 1.2);
xlabel('Frequency (Hz)'); ylabel('|\Theta(f)|'); title('FFT of \theta(t)');
xlim([0 5]); grid on;

end

% =========================================================================
% توابع اصلاح شده
% =========================================================================

function Ft = force(t, tspan, F_noise_array)
    % تحریک سینوسی پایه
    base_force = 10 * sin(2*pi*0.5*t); 
    
    % استخراج نویز در لحظه t با استفاده از درون‌یابی
    noise_at_t = interp1(tspan, F_noise_array, t, 'linear', 'extrap');
    
    Ft = base_force + noise_at_t;
end

function Tt = torque(t, tspan, T_noise_array, t_phases)
    % ایجاد یک اغتشاش نرم با ترکیب 3 فرکانس مختلف
    freqs = [0.8, 2.2, 4.5];
    amps = [5, 2, 1];
    
    % گشتاور پایه
    base_torque = sum(amps .* sin(2*pi*freqs*t + t_phases));
    
    % استخراج نویز ضربه‌ای (WGN) در لحظه t
    noise_at_t = interp1(tspan, T_noise_array, t, 'linear', 'extrap');
    
    Tt = base_torque + noise_at_t;
end

function dydt = system_dynamics(t,y,M,m,c,ct,IG,L,k,kt,g, tspan, F_noise_array, T_noise_array, t_phases)
    q = [y(1); y(3)];
    dq = [y(2); y(4)];

    M_mat = [(M+m),              (m*L*cos(q(2)));
             (m*L*cos(q(2))),    (m*L^2+IG)];
         
    C = [c, 0;
         0, ct];
     
    K = [k, 0;
         0, kt];
     
    % ارسال آرایه‌های نویز به توابع نیرو و گشتاور
    Ft = force(t, tspan, F_noise_array);
    Tt = torque(t, tspan, T_noise_array, t_phases);
    
    F_vec = [Ft; Tt];
    
    q_ddot = M_mat \ (F_vec - C*dq - K*q);

    dydt = [y(2); q_ddot(1); y(4); q_ddot(2)];
end