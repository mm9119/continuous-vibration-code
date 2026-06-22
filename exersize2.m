function exersize2()
clc;clear;close all;

M=500;   %Kg
m=10;   %Kg
c=1;  %Ns/m
ct=0.5;  %Nms/rad
L=2;
IG=(1/12)*m*(L^2);
k=10;
kt=2;
g=9.81;
dt=0.001;

tspan=(0:dt:100);
initial_condition=[0,0,10,0];   % in ordor x,x_dot,theta,theta_dot

opts = odeset('RelTol',1e-6,'AbsTol',1e-8);
[t,y]=ode45(@(t,y)system_dynamics(t,y,M,m,c,ct,IG,L,k,kt,g),tspan,initial_condition,opts);

x=y(:,1);
x_dot=y(:,2);
theta=y(:,3);
theta_dot=y(:,4);
x_ddot=zeros(size(t));
theta_ddot=zeros(size(t));
for i=1:length(t)
    dydt=system_dynamics(t(i),y(i,:)',M,m,c,ct,IG,L,k,kt,g);
    x_ddot(i)=dydt(2);
    theta_ddot(i)=dydt(4);
end

figure;
subplot(6,2,1);
plot(t,x);
xlabel('t(s)');
ylabel('x(m)');
title('x')
grid on;

subplot(6,2,2);
plot(t,theta);
ylabel('\theta');
xlabel('t(s)');
title('\theta(degree)');
grid on;

subplot(6,2,3);
plot(t,x_dot);
xlabel('t(s)');
ylabel('v(m/s)');
title('Velocity(m/s)');
grid on;

subplot(6,2,4);
plot(t,theta_dot);
xlabel('t(s)');
ylabel('\theta\_dot');
title('\theta\_dot(deg/s)');
grid on;

subplot(6,2,5);
plot(t,x_ddot);
xlabel('t(s)');
ylabel('x\_ddot');
title('x\_ddot(m/s^2)');
grid on;

subplot(6,2,6);
plot(t,theta_ddot);
xlabel('t(s)');
ylabel('\theta\_ddot');
title('theta\_ddot(deg/s^2)');
grid on;

Fs=1/dt;   % فرکانس نمونه برداری
L_sig=length(t);          % تعداد نقاط سیگنال
Nfft=L_sig;       % طول سیگنال

X_fft=fft(x);
X_fft=X_fft(1:floor(Nfft/2)+1);     % نیمه مثبت
freqs=Fs*(0:floor(Nfft/2))/Nfft;    % محور فرکانس

% figure;
subplot(6,2,7);
plot(freqs,abs(X_fft)/L_sig);
xlabel('Frequency(Hz)');
ylabel('|X(f)|');
title('FFT of x(t)');
xlim([0 5]);
grid on;

TH_fft=fft(theta);
TH_fft=TH_fft(1:floor(Nfft/2)+1);

subplot(6,2,8);
plot(freqs,abs(TH_fft)/L_sig);
xlabel('Frequency(Hz)');
ylabel('|\Theta(f)|');
title('FFT of \theta(t)');
xlim([0 5]);
grid on;

Xd_fft=fft(x_dot)/L_sig;
Xd_fft=Xd_fft(1:floor(Nfft/2)+1);

subplot(6,2,9);
plot(freqs,abs(Xd_fft));
xlabel('Frequency(Hz)');
ylabel('|X\_dot(f)|');
title('FFT of x\_dot(t)');
xlim([0 5]);
grid on;

THd_fft=fft(theta_dot)/L_sig;
THd_fft=THd_fft(1:floor(Nfft/2)+1);

subplot(6,2,10);
plot(freqs,abs(THd_fft));
xlabel('Frequency(Hz)');
ylabel('|\theta\_dot(f)|');
title('FFT of \theta\_dot(t)');
xlim([0 5]);
grid on;

Xdd_fft=fft(x_ddot)/L_sig;
Xdd_fft=Xdd_fft(1:floor(Nfft/2)+1);

subplot(6,2,11);
plot(freqs,abs(Xdd_fft));
xlabel('Frequency(Hz)');
ylabel('|X\_ddot(f)|');
title('FFT of x\_ddot(t)');
xlim([0 5]);
grid on;

THdd_fft=fft(theta_ddot)/L_sig;
THdd_fft=THdd_fft(1:floor(Nfft/2)+1);

subplot(6,2,12);
plot(freqs,abs(THdd_fft));
xlabel('Frequency(Hz)');
ylabel('|\theta\_ddot(f)|');
title('FFT of \theta\_ddot(t)');
xlim([0 5]);
grid on;

end


