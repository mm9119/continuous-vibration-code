function exercize_1()
clc; clear; close all;

% --- پارامترهای سیستم ---
M=120;
m=12;
e=2;
w_rotor=20;
I_G=25;
L=5;
K2=5000;
c=30;

% گام زمانی ثابت برای داشتن فرکانس نمونه‌برداری دقیق در FFT
dt = 0.0001; 
tspan=(0:dt:50);
initial_condition=[0.5;0;0;0];

% --- حل معادلات دیفرانسیل ---
[t,q]=ode45(@(t,q)mkfunc(t,q,M,m,e,w_rotor,I_G,L,K2,c),tspan,initial_condition);

% --- محاسبات FFT (تبدیل فوریه) ---
Fs = 1/dt;               % فرکانس نمونه‌برداری
L_sig = length(t);       % طول سیگنال
f = Fs*(0:floor(L_sig/2))/L_sig; % محور فرکانس

% FFT برای جابجایی x
Y_x = fft(q(:,1));
P2_x = abs(Y_x/L_sig);
P1_x = P2_x(1:floor(L_sig/2)+1);
P1_x(2:end-1) = 2*P1_x(2:end-1);

% FFT برای زاویه theta
Y_theta = fft(q(:,2));
P2_theta = abs(Y_theta/L_sig);
P1_theta = P2_theta(1:floor(L_sig/2)+1);
P1_theta(2:end-1) = 2*P1_theta(2:end-1);

% --- رسم نمودارها ---
figure('Position', [100, 100, 1000, 800]); % بزرگ کردن پنجره شکل برای وضوح بیشتر

% 1. جابجایی x
subplot(3,2,1);
plot(t,q(:,1));
title('x (Time Domain)');
ylabel('x (m)');
xlabel('Time (s)');
grid on;

% 2. جابجایی زاویه‌ای theta
subplot(3,2,2);
plot(t,q(:,2));
title('theta (Time Domain)');
ylabel('theta (rad)');
xlabel('Time (s)');
grid on;

% 3. سرعت x_dot
subplot(3,2,3);
plot(t,q(:,3));
title('x-dot');
ylabel('Velocity (m/s)');
xlabel('Time (s)');
grid on;

% 4. سرعت زاویه‌ای theta_dot
subplot(3,2,4);
plot(t,q(:,4));
title('theta-dot');
ylabel('Angular Velocity (rad/s)');
xlabel('Time (s)');
grid on;

% 5. نمودار FFT برای x
subplot(3,2,5);
plot(f, P1_x, 'b', 'LineWidth', 1.5);
title('FFT of x (Frequency Spectrum)');
ylabel('Amplitude |x(f)|');
xlabel('Frequency (Hz)');
xlim([0 15]); % محدود کردن محور فرکانس برای دیدن بهتر پیک اصلی
grid on;

% 6. نمودار FFT برای theta
subplot(3,2,6);
plot(f, P1_theta, 'r', 'LineWidth', 1.5);
title('FFT of theta (Frequency Spectrum)');
ylabel('Amplitude |\theta(f)|');
xlabel('Frequency (Hz)');
xlim([0 15]); % محدود کردن محور فرکانس برای دیدن بهتر پیک اصلی
grid on;

end