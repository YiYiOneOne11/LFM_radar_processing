function  y=chirpsig(tn,pulsewidth,amp,r,f0,mu,n_PRT,PRT)
%%%%%%%%%%%%%%%%%%%%%参数说明%%%%%%%%%%%%%%%%%%%%%%%%
% 输入：
% tn                  采样时间序列
% pulsewidth          脉冲宽度
% amp                 振幅
% r                   参考距离
% f0                  载频
% mu                  调频率
% n_PRT               第n个脉冲重复周期PRT
% PRT                 脉冲重复周期PRT
%
% 输出：
% y                   二维回波矩阵

C=3e8;                %光速
tobject=2*(r)/C;      %参考距离对应的时延+2*v*Ta/C

win=((tn-tobject)>=(0))&((tn-tobject)<=(pulsewidth));               %窗函数,用于给连续信号截断 （tn-tobject）在[0,Tp]区间内置1，超出区间置0
y=amp*win.*exp(1i*2*pi*f0*(tn+n_PRT*PRT-tobject)).*exp(1i*pi*mu*(tn-tobject).^2);    %加窗后的调频信号
end

