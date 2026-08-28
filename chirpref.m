function  y=chirpref(tn,amp,f0,n,Tr)
%%%%%%%%%%%%%%%%%%%%%参数说明%%%%%%%%%%%%%%%%%%%%%%%%
% 输入：
% tn                  采样时间序列
% amp                 振幅
% r                   参考距离
% f0                  载频
% gama                调频率
% n                   第n个脉冲重复周期PRT
% Tr                  脉冲重复周期PRT
%
% 输出
% y                   参考本振

j=sqrt(-1);
y=amp.*exp(j*2*pi*f0*(tn+(n-1)*Tr));
%请注意参考函数不加窗
%必须加n*Ta,n=k-1,否则不能反映方位多普勒效应
end