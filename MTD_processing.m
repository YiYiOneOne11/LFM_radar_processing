function [rd_map,fd_axis,v_axis] = MTD_processing(In_data,PRF,Fc,N_doppler)
%%%%%%%%%%%%%%%%%%%%%参数说明%%%%%%%%%%%%%%%%%%%%%%%%
% 输入
% In_data             采样时间序列
% PRF                 振幅
% Fc                  参考距离
% N_doppler           载频
% 
% 输出
% rd_map              距离速度二维矩阵
% fd_axis             距离坐标
% v_axis              速度坐标

C = 3e8;
N_pulse = size(In_data,1);

slow_win = hamming(N_pulse,'periodic');
rd_map = fftshift(fft(In_data .* slow_win,N_doppler,1),1) / sum(slow_win);

fd_axis = (-floor(N_doppler/2):ceil(N_doppler/2)-1) * PRF/N_doppler;

lambda = C/Fc;
v_axis = -lambda*fd_axis/2;

% 对速度轴进行翻转
if v_axis(1) > v_axis(end)
    v_axis = fliplr(v_axis);
    fd_axis = fliplr(fd_axis);
    rd_map = flipud(rd_map);
end

end
