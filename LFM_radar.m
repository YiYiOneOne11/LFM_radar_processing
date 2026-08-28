clc;
close all;
clear all;

%%参数设置
C = 3e8;        
PRT = 40e-6;         %脉冲重复周期
PRF = 1/PRT;         %脉冲重复频率
Tp = 4e-6;           %脉冲宽度
B = 24e6;
mu = B/Tp;           %调频斜率
N = 64;              %脉冲个数

Fc = 15e9;           %载频
Fs = 10*B;           %采样率
Ts = 1/Fs;           %采样周期
N_Tp = Tp * Fs;

delta_R = C/2*B;
delta_V = C/(2*Fc*N*Tp);

%% 目标场景构建
R0 = 1000;                                %波门中心距离
N_fast = floor(floor(N_Tp)*3);            %快时间窗口采样点数
t_slow = (0:N-1)/PRF;                     %慢时间序列
Tstart = 2*R0/C-N_fast/2/Fs;              %快时间采样起始时间
Tend = 2*R0/C+(N_fast/2-1)/Fs;            %快时间采样最终时间
t_fast = (Tstart:Ts:Tend);                %快时间采样时间序列

%% 目标构建
target=4;                               %目标数量
amp=1;                                  %目标的幅值                                                                                
R_team=[100,0,0,0];
R0=R0+R_team(1:target);                 %目标距离
V_team=[100,58,86,-100];                %目标速度
R=zeros(target,N);
for i=1:target
    R(i,:)=R0(i)+V_team(i)*t_slow;
end

%% 回波
echo_i = zeros(N,N_fast);
for i = 1:N
    for k = 1:target
        echo_i(i,:) = echo_i(i,:) + ...
            chirpsig(t_fast,Tp,amp,R(k,i),Fc,mu,i-1,PRT);
    end
end

x_distance=t_fast*C/2;
yy=1:N;
figure,plot(x_distance,real(echo_i(55,:)));

%% 加噪
SNR_dB = -10;

signal_power = amp^2;
noise_power = signal_power / 10^(SNR_dB/10);

noise = sqrt(noise_power/2) .* ...
    (randn(size(echo_i)) + 1i*randn(size(echo_i)));     %生成高斯白噪声

echo_noisy = echo_i + noise;

figure,plot(x_distance,real(echo_noisy(55,:)));

%% 数字下变频
ref_signal = zeros(N,N_fast);
for i=1:N 
    ref_signal(i,:)=chirpref(t_fast,amp,Fc,i,PRT);                   %参考本振
end
down_echo = zeros(N,N_fast);
for i=1:N 
    down_echo(i,:)=echo_noisy(i,:).*conj(ref_signal(i,:));        %下变频
end
figure,plot(real(down_echo(1,:)));

%% 脉冲压缩
y = PC_processing(down_echo,Tp,Fs,mu);
pc_mag = abs(y(64,:));
pc_db = 20*log10(pc_mag/max(pc_mag) + eps);
figure;
plot(x_distance,pc_db);
grid on;
xlabel('距离 / m');
ylabel('归一化幅度 / dB');
title('脉冲压缩结果');
ylim([-80,5]);

%% MTD：在每个距离单元上沿慢时间做 Doppler FFT
N_doppler = N;                         % 可改为 256，仅插值显示，不提高真实分辨率
[rd_map,fd_axis,v_axis] = MTD_processing(y,PRF,Fc,N_doppler);

rd_mag = abs(rd_map);
rd_db = 20*log10(rd_mag/max(rd_mag(:)) + eps);

figure;
imagesc(x_distance,v_axis,rd_db);
axis xy;
xlabel('距离 / m');
ylabel('径向速度 / (m/s)，正值表示远离');
title('MTD 距离-速度谱');
colorbar;
clim([-60,0]);

