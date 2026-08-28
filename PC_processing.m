function y = PC_processing(In_data,Tp,Fs,mu)
%%%%%%%%%%%%%%%%%%%%%参数说明%%%%%%%%%%%%%%%%%%%%%%%%
% In_data             二维回波矩阵
% Tp                  脉冲宽度
% Fs                  快时间维采样率
% mu                  调频斜率

[~,N_fast] = size(In_data);
Ns = round(Tp*Fs);
t = (0:Ns-1)/Fs;

% 发射 LFM 参考信号
sref = exp(1i*pi*mu*t.^2);

% 加窗抑制旁瓣
win = hamming(Ns).';
sref = sref .* win;

% 匹配滤波器频响，补零到快时间长度
H = conj(fft(sref,N_fast));         %fft会自动补零

% 沿快时间维进行脉冲压缩
y = ifft(fft(In_data,[],2).*H,[],2);

end