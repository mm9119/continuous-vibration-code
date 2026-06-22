function exersize2()
clc; clear; close all;

% --- پارامترهای سیستم ---
M = 100;    % Kg
m = 15;     % Kg
c = 3;      % Ns/m
ct = 1.5;   % Nms/rad
L = 4;      % m
IG = (1/12)*m*(L^2);
k = 20;     % N/m
kt = 5;     % Nm/rad
g = 9.81;   % m/s^2
dt = 0.001; % s

tspan = (0:dt:100);
% شرایط اولیه: [x , x_dot , theta , theta_dot]
% توجه: اگر theta بر حسب درجه است، در معادلات سینوسی دقت کنید یا آن را به رادیان تبدیل کنید.
% در اینجا فرض بر این است که 10 رادیان مد نظر شما نبوده و منظورتان درجه بوده است، 
% اما توابع سینوس در متلب رادیان می‌گیرند. بهتر است زاویه اولیه کوچک باشد.
initial_condition = [50, 0, 25, 0];  

opts = odeset('RelTol',1e-6,'AbsTol',1e-8);
[t,y] = ode45(@(t,y)system_dynamics(t,y,M,m,c,ct,IG,L,k,kt,g), tspan, initial_condition, opts);

% استخراج پاسخ‌ها
x = y(:,1);
x_dot = y(:,2);
theta = y(:,3);
theta_dot = y(:,4);

% --- محاسبات FFT ---
Fs = 1/dt;               % فرکانس نمونه برداری
L_sig = length(t);       % تعداد نقاط سیگنال
Nfft = L_sig;            % طول سیگنال
freqs = Fs*(0:floor(Nfft/2))/Nfft; % محور فرکانس

% FFT برای x
X_fft = fft(x);
X_fft = X_fft(1:floor(Nfft/2)+1);

% FFT برای theta
TH_fft = fft(theta);
TH_fft = TH_fft(1:floor(Nfft/2)+1);

% --- رسم 6 نمودار درخواستی ---
figure('Position', [100, 100, 1000, 800]); % تنظیم اندازه پنجره

% 1. جابجایی x
subplot(3,2,1);
plot(t, x, 'b', 'LineWidth', 1.2);
xlabel('t (s)'); ylabel('x (m)'); title('Displacement x'); grid on;

% 2. سرعت x_dot
subplot(3,2,3);
plot(t, x_dot, 'b', 'LineWidth', 1.2);
xlabel('t (s)'); ylabel('v (m/s)'); title('Velocity x\_dot'); grid on;

% 3. جابجایی زاویه‌ای theta
subplot(3,2,2);
plot(t, theta, 'r', 'LineWidth', 1.2);
xlabel('t (s)'); ylabel('\theta'); title('Angle \theta'); grid on;

% 4. سرعت زاویه‌ای theta_dot
subplot(3,2,4);
plot(t, theta_dot, 'r', 'LineWidth', 1.2);
xlabel('t (s)'); ylabel('\theta\_dot'); title('Angular Velocity \theta\_dot'); grid on;

% 5. FFT برای x
subplot(3,2,5);
plot(freqs, abs(X_fft)/L_sig, 'b', 'LineWidth', 1.2);
xlabel('Frequency (Hz)'); ylabel('|X(f)|'); title('FFT of x(t)');
xlim([0 0.25]); grid on;

% 6. FFT برای theta
subplot(3,2,6);
plot(freqs, abs(TH_fft)/L_sig, 'r', 'LineWidth', 1.2);
xlabel('Frequency (Hz)'); ylabel('|\Theta(f)|'); title('FFT of \theta(t)');
xlim([0 0.25]); grid on;

end
