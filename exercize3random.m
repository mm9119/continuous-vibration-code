function exercize3random()
clc;clear;close all;

n = 5;         % تعداد مودها
L = 2.0;       % طول تیر (m)
rhoA = 4.0;    % جرم واحد طول (kg/m)
EI = 1500.0;   % صلابت خمشی (N.m^2)
k = 10000.0;    % سفتی فنر (N/m)
c = 300.0;     % ضریب میرایی (N.s/m)

% 2. تشکیل ماتریس‌ها با انتگرال‌گیری مستقیم عددی 
M = zeros(n, n);
C = zeros(n, n);
K = zeros(n, n);

x_vec = linspace(0, L, 1000); 

for i = 1:n
    for j = 1:n
        phi_i = sin(i * pi * x_vec / L);
        phi_j = sin(j * pi * x_vec / L);
        phi_j_4th = (j * pi / L)^4 .* sin(j * pi * x_vec / L);
        
        % انتگرال‌گیری با روش ذوزنقه‌ای (trapz) برای سرعت بالا
        M(i,j) = trapz(x_vec, rhoA .* phi_i .* phi_j);
        K_beam = trapz(x_vec, EI .* phi_i .* phi_j_4th);
        
        phi_i_L2 = sin(i * pi * (L/2) / L);
        phi_j_L2 = sin(j * pi * (L/2) / L);
        
        K_spring = k * phi_i_L2 * phi_j_L2;
        C_damper = c * phi_i_L2 * phi_j_L2;
        
        K(i,j) = K_beam + K_spring;
        C(i,j) = C_damper;
    end
end

% 3. پیش‌تولید سیگنال نویز با استفاده از wgn
t_end = 10; 
t_force = linspace(0, t_end, 5000); 

% تعیین قدرت نویز بر حسب دسی‌بل وات (dBW)
noise_power_dBW = 50; 

% تولید نویز سفید گاوسی با توان مشخص شده
noise_vec = wgn(1, length(t_force), noise_power_dBW); 

% 4. حل معادلات دیفرانسیل با حلگر مخصوص معادلات سخت
tspan = [0 t_end]; 
y0 = zeros(2*n, 1); 

% === تغییر برای ارتعاشات وادار تصادفی ===
% برای اینکه اثر خالص نیروی رندوم را ببینیم، جابجایی‌های اولیه صفر در نظر گرفته شده‌اند
y0(1) = 0.0;  
y0(2) = 0.0;
% ================================

opts = odeset('MaxStep', 0.005);
[t, y_out] = ode15s(@(t, y) beam_dyn(t, y, M, C, K, t_force, noise_vec, n, L), tspan, y0, opts);

% 5. استخراج پاسخ‌ها
q = y_out(:, 1:n);            
q_dot = y_out(:, n+1:2*n);   

phi_L4 = zeros(n, 1);
phi_L2 = zeros(n, 1);
for i = 1:n
    phi_L4(i) = sin(i * pi * (L/4) / L);
    phi_L2(i) = sin(i * pi * (L/2) / L);
end

disp_L4 = q * phi_L4;
vel_L4 = q_dot * phi_L4;
disp_L2 = q * phi_L2;

accel_L4 = zeros(length(t), 1);
Force_signal = zeros(length(t), 1);

for i = 1:length(t)
    F_t = excitation_force(t(i), t_force, noise_vec); 
    Force_signal(i) = F_t; 
    
    Q = zeros(n, 1);
    for j_mode = 1:n
        Q(j_mode) = F_t * sin(j_mode * pi * (L/4) / L);
    end
    
    q_ddot = M \ (Q - C*q_dot(i,:)' - K*q(i,:)');
    accel_L4(i) = q_ddot' * phi_L4;
end

% 6. تحلیل فرکانسی (FFT)
Fs = 200; 
t_uniform = (t(1):1/Fs:t(end))';
disp_uniform = interp1(t, disp_L4, t_uniform, 'spline');

L_fft = length(t_uniform);
Y_fft = fft(disp_uniform);
P2 = abs(Y_fft / L_fft);
P1 = P2(1:floor(L_fft/2)+1);
P1(2:end-1) = 2*P1(2:end-1);
f = Fs * (0:floor(L_fft/2)) / L_fft;

% 7. رسم نمودارها
figure('Name', sprintf('تحلیل سریع ارتعاشات تیر برای %d مود (نویز WGN)', n), 'Color', 'w', 'Position', [10, 50, 1400, 900]);

subplot(4,2,1); plot(t, Force_signal, 'k'); title('1. نیروی تحریک (Force)'); ylabel('F (N)'); grid on;
subplot(4,2,2); plot(t, q); title(sprintf('2. پاسخ‌های مودی (%d مود)', n)); ylabel('q(t)'); grid on;
subplot(4,2,3); plot(t, disp_L4, 'b'); title('3. جابجایی در x = L/4'); ylabel('x (m)'); grid on;
subplot(4,2,4); plot(t, disp_L2, 'm'); title('4. جابجایی در x = L/2'); ylabel('x (m)'); grid on;
subplot(4,2,5); plot(t, vel_L4, 'g'); title('5. سرعت در x = L/4'); ylabel('v (m/s)'); grid on;
subplot(4,2,6); plot(t, accel_L4, 'r'); title('6. شتاب در x = L/4'); ylabel('a (m/s^2)'); grid on;
subplot(4,2,7); plot(disp_L4, vel_L4, 'k'); title('7. فضای فاز در x = L/4'); xlabel('جابجایی (m)'); ylabel('سرعت (m/s)'); grid on;
subplot(4,2,8); plot(f, P1, 'k', 'LineWidth', 1.2); title('8. محتوای فرکانسی (FFT)'); xlabel('فرکانس (Hz)'); ylabel('دامنه'); xlim([0 50]); grid on;

end

% =========================================================================
% توابع کمکی
% =========================================================================

function F = excitation_force(t, t_force, noise_vec)
    % استخراج مقدار نویز در لحظه t با استفاده از درون‌یابی خطی روی آرایه پیش‌تولید شده
    F = interp1(t_force, noise_vec, t, 'linear', 0);
end

function dydt = beam_dyn(t, y, M, C, K, t_force, noise_vec, n, L)
    F_t = excitation_force(t, t_force, noise_vec);
    
    Q = zeros(n, 1);
    for i = 1:n
        Q(i) = F_t * sin(i * pi * (L/4) / L);
    end
          
    q = y(1:n);      
    q_dot = y(n+1:2*n);  
    
    q_ddot = M \ (Q - C*q_dot - K*q);
    dydt = [q_dot; q_ddot];
end