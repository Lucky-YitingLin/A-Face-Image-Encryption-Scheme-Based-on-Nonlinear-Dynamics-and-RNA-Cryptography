%% 2025.1.3  UAVS 
clear;clc; close all;
%% 预处理
P= imread('./misc/4.1.01.tiff');
[h,w,~] = size(P);
% w=w/3;
%PR = P0(:,:,1);PG = P0(:,:,2);PB = P0(:,:,3);
% 序列生成
[S1,S2,S3,S4,S5,S6]=chaotic_2d(P);
s1=double(mod(floor(S1*(10^32-1)),255))+1;
s2=double(mod(floor(S2*(10^32-1)),255))+1;
s6=uint8(mod(floor(S6*(10^32-1)),255))+1;
sr6=reshape(s6(1:h*w),h,w);
sg6=reshape(s6(h*w+1:h*w*2),h,w);
sb6=reshape(s6(2*h*w+1:h*w*3),h,w);
%% 块置换
KK=[s1(1) s1(2) s2(1) s2(2)];
KC = double(P);
% switch para
%     case 'encryption'
% round one
s1 = cat(3,reshape(s1(1:h*w),[h,w]),reshape(s1(h*w+1:2*h*w),[h,w]), reshape(s1(2*h*w+1:3*h*w),[h,w]));
KC1 = SpatialTrans(KC,'encryption',s1);
KC2 = ChaoticMagicTrans(KC1,'encryption',s2);
KC3 = BlockScram_EnAlgorithm(KC2,KK,4); % 块置换模块加密
C1 = Substitution(KC3,'encryption',s1);

%% RNA加密
CR1 = C1(:,:,1);CG1 = C1(:,:,2);CB1 = C1(:,:,3);
%R通道
CR2=RNAcoding(CR1,S3,S4,S5);
%G通道
%[SR1,SR2,SR3,SR4,SR5,SR6]=chaotic_2d(CR2);
CG2=RNAcoding(CG1,S3,S4,S5);
%B通道
%[SG1,SG2,SG3,SG4,SG5,SG6]=chaotic_2d(CG2);
CB2=RNAcoding(CB1,S3,S4,S5);
%合成
%C2(:,:,1)=CR2;C2(:,:,2)=CG2;C2(:,:,3)=CB2;
%% 比特操作扩散
CR3 = ImageSub(CR2,sr6,'en');
CG3 = ImageSub(CG2,sg6,'en');
CB3 = ImageSub(CB2,sb6,'en');
%合成
C3(:,:,1)=CR3;C3(:,:,2)=CG3;C3(:,:,3)=CB3;
figure(121)
imshow(P)
figure(122)
imshow(uint8(C3))





%% 子函数

%序列生成
 function [s1,s2,s3,s4,s5,s6] = chaotic_2d(P)
[h,w,~]=size(P);
hh=hash(P,"MD5");
key1=0;
for i=0:7
    key1=hh(4.*i+1)+key1;
end
a2=mod(key1,100);

key2=0;
for i=0:7
    key2=hh(4.*i+2)+key2;
end
b2=mod(key2,100);

x(1)=0;
for i=0:7
    x(1)=hh(4.*i+3)+x(1);
end
x2(1)=0.1+x(1)/10000;

y(1)=0;
for i=0:7
    y(1)=hh(4.*i+4)+y(1);
end
y2(1)=0.1+y(1)/10000;
r = 2000;%舍弃次数
for i=2:r+(40*h*w)
     x2(i)=sin((a2.*pi.^2)./(x2(i-1).*y2(i-1)));
     y2(i)=sin(b2.*pi.^2.*x2(i-1).*(1-y2(i-1))); 
end
s1=x2(1,r+1:r+(8*w*h));
s2=x2(1,r+1+(8*w*h):r+(h*w*10));
s3=y2(1,r+1:r+(8*w*h));
s4=y2(1,r+1+(8*w*h):r+(h*w*16));
s5=y2(1,r+1+(h*w*16):r+(40*h*w));
s6=x2(1,r+(h*w*10)+1:r+(h*w*13));
end

 
 %块置换
 %% 空间值排序
function T = SpatialTrans(P,para,S)
[r,c,p] = size(P);
T = zeros(r,c,p);
[~,I] = sort(S,3);
switch para
    case'encryption'
        for k = 1:p
            for i = 1:r
                for j =1:c
                    T(i,j,k) = P(i,j,I(i,j,k));
                end
            end
        end
    case'decryption'
        for k = 1:p
            for i = 1:r
                for j =1:c
                    T(i,j,I(i,j,k)) = P(i,j,k);
                end
            end
        end
end
end

%% 在单一平面位置改变
function C = ChaoticMagicTrans( P,para,S)
[r,c,p] = size(P);
R1 = S(1:r);   C1 = S(r+1:r+c);
R2 = S(r+c+1:2*r+c);   C2 = S(2*r+c+1:2*r+2*c);
R3 = S(2*r+2*c+1:3*r+2*c);  C3 = S(3*r+2*c+1:3*r+3*c);
[~,I1] = sort(R1); [~,J1] = sort(C1);
[~,I2] = sort(R2); [~,J2] = sort(C2);
[~,I3] = sort(R3); [~,J3] = sort(C3);
S1 = zeros(r,c);
for m = 1:r
    for n = 1:c
        it = mod(n+I1(m)-1,c) + 1;
        S1(m,n) = J1(it);
    end
end
S2 = zeros(r,c);
for m = 1:r
    for n = 1:c
        it = mod(n+I2(m)-1,c) + 1;
        S2(m,n) = J2(it);
    end
end
S3 = zeros(r,c);
for m = 1:r
    for n = 1:c
        it = mod(n+I3(m)-1,c) + 1;
        S3(m,n) = J3(it);
    end
end
S_c = cat(3,S1,S2,S3);
C = P;
switch para
    case 'encryption'
        for k = 1:p
            for j = 1:c
                for i = 1:r
                    tr = i;
                    cc = S_c(i,j,k);
                    m = mod(-S_c(1,j,k)+i-1,r) + 1;
                    n = S_c(mod(-S_c(1,j,k)+i-1,r)+1, j, k);
                    C(m,n,k) = P(tr,cc,k);
                end
            end
        end
    case 'decryption'
        for k = 1:p
            for j = 1:c
                for i = 1:r
                    tr = i;
                    cc = S_c(i,j,k);
                    m = mod(S_c(1,j,k) + i - 1,r) + 1;
                    n = S_c(mod(S_c(1,j,k)+i-1,r)+1, j,k);
                    C(m,n,k) = P(tr,cc,k);
                end
            end
        end

end
end
%% 值改变
function C = Substitution(P,para,S)
P = double(P);
[r,c,p] = size(P);
F = 256;
S = floor(S.*2^32);
S = mod(S(:,:,:), F)
C = zeros(r,c,3);
switch para
    case 'encryption'
        for k = 1:p
            for n = 1:c
                for m = 1:r
                    if m == 1 && n == 1 && k == 1
                        C(m,n,k) = mod(P(m,n,k)+P(r,c,3)+S(m,n,k), F);
                    elseif m == 1 && n == 1 && (k ~= 1)
                        C(m,n,k) = mod(P(m,n,k)+C(r,c,k-1)+S(m,n,k), F);
                    elseif m == 1 && (n ~= 1)
                        C(m,n,k) = mod(P(m,n,k)+C(r,n-1,k)+S(m,n,k), F);
                    else
                        C(m,n,k) = mod(P(m,n,k)+C(m-1,n,k)+S(m,n,k), F);
                    end
                end
            end
        end
    case 'decryption'
        for k = p:-1:1
            for n = c:-1:1
                for m = r:-1:1
                    if m == 1 && n == 1 && k == 1
                        C(m,n,k) = mod(P(m,n,k)-C(r,c,3)-S(m,n,k),F);
                    elseif m == 1 && n == 1 && (k ~= 1)
                        C(m,n,k) = mod(P(m,n,k)-P(r,c,k-1)-S(m,n,k),F);
                    elseif m == 1 && (n ~= 1)
                        C(m,n,k) = mod(P(m,n,k)-P(r,n-1,k)-S(m,n,k),F);
                    else
                        C(m,n,k) = mod(P(m,n,k)-P(m-1,n,k)-S(m,n,k),F);
                    end
                end
            end
        end
end
end

function D = BlockScram_DeAlgorithm(C,K,fenkuai)

Bx=fenkuai;

%% 使用密钥产生伪随机序列
[m,n,~] = size(C);              %计算图像P的尺寸

S_Len=m*n/(Bx*Bx);              %序列长度，这里各个伪随机序列的长度一样，故统一用S_Len表示序列长度

rng(K(1));                      %控制随机数生成器，随机数生成器randi()的种子设置为0
S1=randi([1,m*n/(Bx*Bx)],1,S_Len);  %返回一个由介于1和m*n/64之间的伪随机整数组成的1×S_Len数组

rng(K(2));                      %控制随机数生成器，随机数生成器randi()的种子设置为1
S2=randi([0,5],1,S_Len);       %返回一个由介于0和5之间的伪随机整数组成的1×S_Len数组

rng(K(3));
S3=randi([0,1],1,S_Len);

rng(K(4));
S4=randi([0,5],1,S_Len);

%% 密文8×8分块 或 16×16分块

Block=zeros(Bx,Bx,3,m/Bx,n/Bx);%5维数组，以8×8×3大小的数组作为5维数组的元素
for i=1:m/Bx
    for j=1:n/Bx
        Block(:,:,:,i,j)=C((i-1)*Bx+1:i*Bx,(j-1)*Bx+1:j*Bx,:);
    end
end


%% 解密程序1，置乱颜色分量解密
for i=1:m/Bx
    for j=1:n/Bx
        switch S4(i*j)
            case 1      %RBG->RGB，第2个颜色分量与第3个颜色分量相互交换，使用异或操作进行数据变换，
                Block(:,:,2,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));
                Block(:,:,3,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));
                Block(:,:,2,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));

            case 2      %GRB->RGB,第1个颜色分量与第2个颜色分量相互交换
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,2,i,j));
                Block(:,:,2,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,2,i,j));
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,2,i,j));

            case 3      %BGR->RGB,第1个颜色分量与第3个颜色分量相互交换
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,3,i,j));
                Block(:,:,3,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,3,i,j));
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,3,i,j));

            case 4      %BRG->BGR->RGB,分两步进行，首先第2个颜色分量与第3个颜色分量相互交换，再第1个颜色分量与第3个颜色分量相互交换
                Block(:,:,2,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));
                Block(:,:,3,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));
                Block(:,:,2,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));

                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,3,i,j));
                Block(:,:,3,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,3,i,j));
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,3,i,j));

            case 5      %GBR->GRB->RGB,分两步进行，首先第2个颜色分量与第3个颜色分量相互交换，再第1个颜色分量与第2个颜色分量相互交换
                Block(:,:,2,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));
                Block(:,:,3,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));
                Block(:,:,2,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));

                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,2,i,j));
                Block(:,:,2,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,2,i,j));
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,2,i,j));

            otherwise
                Block(:,:,:,i,j)=Block(:,:,:,i,j);      %不做处理
        end
    end
end


%% 解密程序2，负-正变换的解密
for i=1:m/Bx
    for j=1:n/Bx
        if S3(i*j)==1
            Block(:,:,:,i,j)=bitxor(Block(:,:,:,i,j),S3(i*j));
        else
            Block(:,:,:,i,j)=255-Block(:,:,:,i,j);
        end
    end
end
%% 解密程序3，块旋转和翻转的解密
for i=1:m/Bx
    for j=1:n/Bx
        % 若S2(i*j)==0，则不旋转块，即不做操作
        switch S2(i*j)
            case 1              %逆时针旋转90°
                for k=1:Bx/2
                    for l=1:Bx/2
                        t=Block(k,l,:,i,j);
                        Block(k,l,:,i,j)=Block(l,Bx+1-k,:,i,j);
                        Block(l,Bx+1-k,:,i,j)=Block(Bx+1-k,Bx+1-l,:,i,j);
                        Block(Bx+1-k,Bx+1-l,:,i,j)=Block(Bx+1-l,k,:,i,j);
                        Block(Bx+1-l,k,:,i,j)=t;
                    end
                end

            case 2              %顺时针旋转180°
                for k=1:Bx/2
                    for l=1:Bx/2
                        t1=Block(k,l,:,i,j);
                        Block(k,l,:,i,j)=Block(Bx+1-k,Bx+1-l,:,i,j);
                        Block(Bx+1-k,Bx+1-l,:,i,j)=t1;

                        t2=Block(k,l+Bx/2,:,i,j);
                        Block(k,l+Bx/2,:,i,j)=Block(Bx+1-k,Bx/2+1-l,:,i,j);
                        Block(Bx+1-k,Bx/2+1-l,:,i,j)=t2;
                    end
                end

            case 3              %顺时针旋转90°
                for k=1:Bx/2
                    for l=1:Bx/2
                        t=Block(k,l,:,i,j);
                        Block(k,l,:,i,j)=Block(Bx+1-l,k,:,i,j);
                        Block(Bx+1-l,k,:,i,j)=Block(Bx+1-k,Bx+1-l,:,i,j);
                        Block(Bx+1-k,Bx+1-l,:,i,j)=Block(l,Bx+1-k,:,i,j);
                        Block(l,Bx+1-k,:,i,j)=t;
                    end
                end

            case 4
                for k=1:Bx/2
                    for l=1:Bx/2
                        t1=Block(k,l,:,i,j);
                        Block(k,l,:,i,j)=Block(k,Bx+1-l,:,i,j);
                        Block(k,Bx+1-l,:,i,j)=t1;

                        t2=Block(Bx/2+k,l,:,i,j);
                        Block(Bx/2+k,l,:,i,j)=Block(Bx/2+k,Bx+1-l,:,i,j);
                        Block(Bx/2+k,Bx+1-l,:,i,j)=t2;
                    end
                end

            case 5
                for k=1:Bx/2
                    for l=1:Bx/2
                        t1=Block(k,l,:,i,j);
                        Block(k,l,:,i,j)=Block(Bx+1-k,l,:,i,j);
                        Block(Bx+1-k,l,:,i,j)=t1;

                        t2=Block(k,Bx/2+l,:,i,j);
                        Block(k,Bx/2+l,:,i,j)=Block(Bx+1-k,Bx/2+l,:,i,j);
                        Block(Bx+1-k,Bx/2+l,:,i,j)=t2;
                    end
                end
            otherwise
        end
    end
end


%% 解密程序4，块置乱解密
for i=m*n/(Bx*Bx):-1:1
    t=Block(:,:,:,S1(i));
    Block(:,:,:,S1(i))=Block(:,:,:,i);
    Block(:,:,:,i)=t;
end

D=zeros(m,n,3);
for i=1:m/Bx
    for j=1:n/Bx
        D((i-1)*Bx+1:i*Bx,(j-1)*Bx+1:j*Bx,:)=Block(:,:,:,i,j);
    end
end

end

function C = BlockScram_EnAlgorithm(I,K,fenkuai)

Bx=fenkuai;

%先把图像补成行数和列数均为8的倍数的矩阵
[m0,n0,~] = size(I);    %计算图像P的尺寸
m1=Bx-mod(m0,Bx);         %计算需要增加的行数
if m1==Bx
    m1=0;
end
n1=Bx-mod(n0,Bx);         %计算需要增加的列数
if n1==Bx
    n1=0;
end
m=m0+m1;
n=n0+n1;
P=zeros(m,n,3);          %矩阵P1行数和列数均为8的倍数
P(1:m0,1:n0,:)=I;

%明文分块
Block=zeros(Bx,Bx,3,m/Bx,n/Bx);%5维数组，以8×8×3大小的数组作为5维数组的元素
for i=1:m/Bx
    for j=1:n/Bx
        Block(:,:,:,i,j)=P((i-1)*Bx+1:i*Bx,(j-1)*Bx+1:j*Bx,:);
    end
end

%5D数组Block转成3D图像矩阵P2
P1=zeros(m,n,3);
for i=1:m/Bx
    for j=1:n/Bx
        P1((i-1)*Bx+1:i*Bx,(j-1)*Bx+1:j*Bx,:)=Block(:,:,:,i,j);
    end
end



%% 使用密钥产生伪随机序列

S_Len=m*n/(Bx*Bx);              %序列长度，这里各个伪随机序列的长度一样，故统一用S_Len表示序列长度

rng(K(1));                      %控制随机数生成器，随机数生成器randi()的种子设置为0
S1=randi([1,m*n/(Bx*Bx)],1,S_Len);  %返回一个由介于1和m*n/64之间的伪随机整数组成的1×S_Len数组

rng(K(2));                      %控制随机数生成器，随机数生成器randi()的种子设置为1
S2=randi([0,5],1,S_Len);       %返回一个由介于0和5之间的伪随机整数组成的1×S_Len数组

rng(K(3));
S3=randi([0,1],1,S_Len);

rng(K(4));
S4=randi([0,5],1,S_Len);

%% 加密程序1，块置乱加密

%Block的子块根据随机序列S1置乱
for i=1:m*n/(Bx*Bx)
    t=Block(:,:,:,i);
    Block(:,:,:,i)=Block(:,:,:,S1(i));
    Block(:,:,:,S1(i))=t;
end


%% 加密程序2，块旋转和反转加密
for i=1:m/Bx
    for j=1:n/Bx
        % 若S2(i*j)==0，则不旋转块，即不做操作
        switch S2(i*j)
            case 1              %顺时针旋转90°
                for k=1:Bx/2
                    for l=1:Bx/2
                        t=Block(k,l,:,i,j);
                        Block(k,l,:,i,j)=Block(Bx+1-l,k,:,i,j);
                        Block(Bx+1-l,k,:,i,j)=Block(Bx+1-k,Bx+1-l,:,i,j);
                        Block(Bx+1-k,Bx+1-l,:,i,j)=Block(l,Bx+1-k,:,i,j);
                        Block(l,Bx+1-k,:,i,j)=t;
                    end
                end

            case 2              %顺时针旋转180°
                for k=1:Bx/2
                    for l=1:Bx/2
                        t1=Block(k,l,:,i,j);
                        Block(k,l,:,i,j)=Block(Bx+1-k,Bx+1-l,:,i,j);
                        Block(Bx+1-k,Bx+1-l,:,i,j)=t1;

                        t2=Block(k,l+Bx/2,:,i,j);
                        Block(k,l+Bx/2,:,i,j)=Block(Bx+1-k,Bx/2+1-l,:,i,j);
                        Block(Bx+1-k,Bx/2+1-l,:,i,j)=t2;
                    end
                end

            case 3              %顺时针旋转270°
                for k=1:Bx/2
                    for l=1:Bx/2
                        t=Block(k,l,:,i,j);
                        Block(k,l,:,i,j)=Block(l,Bx+1-k,:,i,j);
                        Block(l,Bx+1-k,:,i,j)=Block(Bx+1-k,Bx+1-l,:,i,j);
                        Block(Bx+1-k,Bx+1-l,:,i,j)=Block(Bx+1-l,k,:,i,j);
                        Block(Bx+1-l,k,:,i,j)=t;
                    end
                end

            case 4              %水平翻转
                for k=1:Bx/2
                    for l=1:Bx/2
                        t1=Block(k,l,:,i,j);
                        Block(k,l,:,i,j)=Block(k,Bx+1-l,:,i,j);
                        Block(k,Bx+1-l,:,i,j)=t1;

                        t2=Block(Bx/2+k,l,:,i,j);
                        Block(Bx/2+k,l,:,i,j)=Block(Bx/2+k,Bx+1-l,:,i,j);
                        Block(Bx/2+k,Bx+1-l,:,i,j)=t2;
                    end
                end

            case 5              %垂直翻转
                for k=1:Bx/2
                    for l=1:Bx/2
                        t1=Block(k,l,:,i,j);
                        Block(k,l,:,i,j)=Block(Bx+1-k,l,:,i,j);
                        Block(Bx+1-k,l,:,i,j)=t1;

                        t2=Block(k,Bx/2+l,:,i,j);
                        Block(k,Bx/2+l,:,i,j)=Block(Bx+1-k,Bx/2+l,:,i,j);
                        Block(Bx+1-k,Bx/2+l,:,i,j)=t2;
                    end
                end

            otherwise

        end
    end
end


%% 加密程序3，负-正变换


% for i=1:m/Bx
%     for j=1:n/Bx
%        if  S3(i*j)==1
%            Block(:,:,:,i,j)=Block(:,:,:,i,j)-128+S3(i*j);
%        else
%            Block(:,:,:,i,j)=Block(:,:,:,i,j)+128-S3(i*j);
%        end
%     end
% end

for i=1:m/Bx
    for j=1:n/Bx
        if S3(i*j)==1
            Block(:,:,:,i,j)=bitxor(Block(:,:,:,i,j),S3(i*j));

        else
            Block(:,:,:,i,j)=255-Block(:,:,:,i,j);
        end
    end
end


%% 加密程序4，置乱颜色分量
for i=1:m/Bx
    for j=1:n/Bx
        switch S4(i*j)
            case 1      %RGB->RBG，颜色分量按RBG排布，第2个颜色分量与第3个颜色分量相互交换，使用异或操作进行数据变换，
                Block(:,:,2,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));
                Block(:,:,3,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));
                Block(:,:,2,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));

            case 2      %RGB->GRB,颜色分量按GRB排布，第1个颜色分量与第2个颜色分量相互交换
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,2,i,j));
                Block(:,:,2,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,2,i,j));
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,2,i,j));

            case 3      %RGB->BGR,颜色分量按BGR排布，第1个颜色分量与第3个颜色分量相互交换
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,3,i,j));
                Block(:,:,3,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,3,i,j));
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,3,i,j));

            case 4      %RGB->BGR->BRG,颜色分量按BRG排布，分两步进行，首先第1个颜色分量与第3个颜色分量相互交换，再第2个颜色分量与第3个颜色分量相互交换
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,3,i,j));
                Block(:,:,3,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,3,i,j));
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,3,i,j));

                Block(:,:,2,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));
                Block(:,:,3,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));
                Block(:,:,2,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));

            case 5      %RGB->GRB->GBR,颜色分量按GBR排布，分两步进行，首先第1个颜色分量与第2个颜色分量相互交换，再第2个颜色分量与第3个颜色分量相互交换
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,2,i,j));
                Block(:,:,2,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,2,i,j));
                Block(:,:,1,i,j)=bitxor(Block(:,:,1,i,j),Block(:,:,2,i,j));

                Block(:,:,2,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));
                Block(:,:,3,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));
                Block(:,:,2,i,j)=bitxor(Block(:,:,2,i,j),Block(:,:,3,i,j));

            otherwise
                Block(:,:,:,i,j)=Block(:,:,:,i,j);      %不做处理
        end
    end
end

%% 密文
for i=1:m/Bx
    for j=1:n/Bx
        C((i-1)*Bx+1:i*Bx,(j-1)*Bx+1:j*Bx,:)=Block(:,:,:,i,j);
    end
end

end
%% RNA子函数
function CR = RNAcoding(P,s2,s3,s4)

[h,w]=size(P);
ss2=s2(1,1:h*w);
encode=mod(floor(mod(((abs(ss2)-floor(abs(ss2)))*10^15),10^8)),8)+1;
s2k=s2(1,h*w+1:2*h*w);
s2kk=mod(floor(mod(((abs(s2k)-floor(abs(s2k)))*10^15),10^8)),256);
os=s3(1,1:4*h*w);%运算控制序列
os1=mod(floor(mod(((abs(os)-floor(abs(os)))*10^15),10^8)),6)+1;
decode=s4(1,1:h*w);
decode1=mod(floor(mod(((abs(decode)-floor(abs(decode)))*10^15),10^8)),8)+1;
% ss3=s3(1,1:h*w);
% ss2=s2(1,1:4*h*w);
% ss4=s4(1,1:h*w);
% sss3=mod(floor(mod(((abs(ss3)-floor(abs(ss3)))*10^15),10^8)),6);
% sss4=mod(floor(mod(((abs(ss4)-floor(abs(ss4)))*10^15),10^8)),6)+1;
% sss21=mod(floor(mod(((abs(ss2)-floor(abs(ss2)))*10^15),10^8),8))+1;
% sss22=mod(floor(mod(((abs(ss2)-floor(abs(ss2)))*10^15),10^8)),256);

%sss2=y2(1,r+1:r+(4*h*w));

%s4=mod(floor(mod(((abs(sss2)-floor(abs(sss2)))*10^15),10^8)),6)+1;
%% 对P编码
% encode1=mod(floor(mod(((abs(sss21)-floor(abs(sss21)))*10^15),10^8)),8)+1;
encode1=reshape(encode,h,w);
RNA_OR=RNA_Dyn_Encode(P,encode1);
%% 构造密钥矩阵
%encode2=mod(floor(mod(((abs(s2)-floor(abs(s2)))*10^15),10^8)),8)+1;
ss2=reshape(s2kk,h,w);
RNA_KR=RNA_Dyn_Encode(ss2,encode1);
%% RNA运算
m=h;n=4*w;
Id=RNA_OR;Kd=RNA_KR;
ss4=uint8(os1);
ss4=reshape(ss4,m,n);
for i=1:m
    for j=1:n
        switch ss4(i,j)
    case 0
        Cd(i,j)=RNA_add(Id(i,j),Kd(i,j));
    case 1
        Cd(i,j)=RNA_sub(Id(i,j),Kd(i,j));
    case 2
        Cd(i,j)=RNA_comp_add(Id(i,j),Kd(i,j));
    case 3
        Cd(i,j)=RNA_comp_sub(Id(i,j),Kd(i,j));
    case 4
        Cd(i,j)=RNA_xor(Id(i,j),Kd(i,j));
    case 5
        Cd(i,j)=RNA_xnor(Id(i,j),Kd(i,j));
    end
    end
end
RNA_OR=Cd;
%% 解码
decode2=reshape(decode1,h,w);
CR=uint8(RNA_Dyn_Decode(RNA_OR,decode2));
end


%% 子子函数
%% 子函数 RNA动态编码
function fv=RNA_Dyn_Encode(array,num)
[H,W]=size(array);
for i=1:H
    for j=1:W
        A(i,4*(j-1)+1)=bitand(array(i,j),192)/64;
        A(i,4*(j-1)+2)=bitand(array(i,j),48)/16;
        A(i,4*(j-1)+3)=bitand(array(i,j),12)/4;
        A(i,4*(j-1)+4)=bitand(array(i,j),3);
        if j/2==fix(j/2) 
% %             disp('OK');
            switch num(i,j/2)
                case 1
%                     disp('1');
%          j1=(j-2)*4+1:(j-2)*4+8 ，推理过程：RNA序列长度是RGB的4倍             
                    for j1=(j-2)*4+1:(j-2)*4+8                    
                        if A(i,j1)==0     fv(i,j1)='A';           
                        elseif A(i,j1)==1 fv(i,j1)='C';            
                        elseif A(i,j1)==2 fv(i,j1)='G';            
                        else              fv(i,j1)='U';            
                        end
                    end
                case 2
%                     disp('2');
                    for j1=(j-2)*4+1:(j-2)*4+8                   
                        if A(i,j1)==0     fv(i,j1)='A';           
                        elseif A(i,j1)==1 fv(i,j1)='G';            
                        elseif A(i,j1)==2 fv(i,j1)='C';            
                        else              fv(i,j1)='U';            
                        end
                    end
                case 3
%                     disp('3');
                    for j1=(j-2)*4+1:(j-2)*4+8                   
                        if A(i,j1)==0     fv(i,j1)='U';           
                        elseif A(i,j1)==1 fv(i,j1)='C';            
                        elseif A(i,j1)==2 fv(i,j1)='G';            
                        else              fv(i,j1)='A';            
                        end
                    end
                case 4
%                     disp('4');
                    for j1=(j-2)*4+1:(j-2)*4+8                    
                        if A(i,j1)==0     fv(i,j1)='U';           
                        elseif A(i,j1)==1 fv(i,j1)='G';            
                        elseif A(i,j1)==2 fv(i,j1)='C';            
                        else              fv(i,j1)='A';            
                        end
                    end
                case 5
%                     disp('5');
                    for j1=(j-2)*4+1:(j-2)*4+8                     
                        if A(i,j1)==0     fv(i,j1)='G';           
                        elseif A(i,j1)==1 fv(i,j1)='U';            
                        elseif A(i,j1)==2 fv(i,j1)='A';            
                        else              fv(i,j1)='C';            
                        end
                    end
                case 6
%                     disp('6');
                    for j1=(j-2)*4+1:(j-2)*4+8                    
                        if A(i,j1)==0     fv(i,j1)='G';           
                        elseif A(i,j1)==1 fv(i,j1)='A';            
                        elseif A(i,j1)==2 fv(i,j1)='U';            
                        else              fv(i,j1)='C';            
                        end
                    end
                case 7
%                     disp('7');
                    for j1=(j-2)*4+1:(j-2)*4+8                   
                        if A(i,j1)==0     fv(i,j1)='C';           
                        elseif A(i,j1)==1 fv(i,j1)='U';            
                        elseif A(i,j1)==2 fv(i,j1)='A';            
                        else              fv(i,j1)='G';            
                        end
                    end
                case 8
%                     disp('8');
                    for j1=(j-2)*4+1:(j-2)*4+8                     
                        if A(i,j1)==0     fv(i,j1)='C';           
                        elseif A(i,j1)==1 fv(i,j1)='A';            
                        elseif A(i,j1)==2 fv(i,j1)='U';            
                        else              fv(i,j1)='G';            
                        end
                    end
            end
        end
    end
end
end
%% 六个运算法则
%% 子函数 RNA加法运算
% DNA 加法运算规则？
% + A U G C
% A A U G C
% U U C A G
% G G A C U
% C C G U A
function Out=RNA_add(char1,char2)
switch char1
    case 'A'
        Out=char2;
    case 'U'   
        if char2=='A' Out='U';
        elseif char2=='U' Out='C';
        elseif char2=='G' Out='A';
        elseif char2=='C' Out='G';
        end
    case 'G'
        if char2=='A' Out='G';
        elseif char2=='U' Out='A';
        elseif char2=='G' Out='C';
        elseif char2=='C' Out='U'; 
        end
    case 'C'    
        if char2=='A' Out='C';
        elseif char2=='U' Out='G';
        elseif char2=='G' Out='U';
        elseif char2=='C' Out='A';
        end
end
end
%% 子函数 RNA减法运算
% DNA 减法运算规则
% －A U G C
% A A G U C
% U U A C G
% G G C A U
% C C U G A
function Out=RNA_sub(char1,char2)
switch char2
    case 'A'
        Out=char1;
    case 'U'      
        if char1=='A' Out='G';
        elseif char1=='U' Out='A';
        elseif char1=='G' Out='C';
        elseif char1=='C' Out='U';
        end
    case 'G'
        if char1=='A' Out='U';
        elseif char1=='U' Out='C';
        elseif char1=='G' Out='A';
        elseif char1=='C' Out='G'; 
        end
    case 'C'    
        if char1=='A' Out='C';
        elseif char1=='U' Out='G';
        elseif char1=='G' Out='U';
        elseif char1=='C' Out='A';
        end
end
end
%% 子函数 RNA补码加法运算
% DNA 补码加法运算规则
% +' A U G C
% A A G U C
% U U A C G
% G G C A U
% C C U G A
function Out=RNA_comp_add(char1,char2)
switch char2
    case 'A'
        if char1=='A' Out='U';
        elseif char1=='U' Out='A';
        elseif char1=='G' Out='C';
        elseif char1=='C' Out='G';
        end
    case 'U'      
        if char1=='A' Out='A';
        elseif char1=='U' Out='G';
        elseif char1=='G' Out='U';
        elseif char1=='C' Out='C';
        end
    case 'G'
        if char1=='A' Out='C';
        elseif char1=='U' Out='U';
        elseif char1=='G' Out='G';
        elseif char1=='C' Out='A'; 
        end
    case 'C'    
        if char1=='A' Out='G';
        elseif char1=='U' Out='C';
        elseif char1=='G' Out='A';
        elseif char1=='C' Out='U';
        end
end
end
%% 子函数 RNA补码减法运算
% DNA 补码减法运算规则
% -' A U G C
% A A G U C
% U U A C G
% G G C A U
% C C U G A
function Out=RNA_comp_sub(char1,char2)
switch char2
    case 'A'
        if char1=='A' Out='U';
        elseif char1=='U' Out='A';
        elseif char1=='G' Out='C';
        elseif char1=='C' Out='G';
        end
    case 'U'      
        if char1=='A' Out='C';
        elseif char1=='U' Out='U';
        elseif char1=='G' Out='G';
        elseif char1=='C' Out='A';
        end
    case 'G'
        if char1=='A' Out='A';
        elseif char1=='U' Out='U';
        elseif char1=='G' Out='G';
        elseif char1=='C' Out='C'; 
        end
    case 'C'    
        if char1=='A' Out='G';
        elseif char1=='U' Out='C';
        elseif char1=='G' Out='A';
        elseif char1=='C' Out='U';
        end
end
end
%% 子函数 RNA异或运算
% RNA异或运算规则
%? A U G C
% A A U G C
% U U A C G
% G G C A T
% C C G U A
function Out=RNA_xor(char1,char2)
switch char2
    case 'A'
        Out=char1;
    case 'U'      
        if char1=='A' Out='U';
        elseif char1=='U' Out='A';
        elseif char1=='G' Out='C';
        elseif char1=='C' Out='G';
        end
    case 'G'
        if char1=='A' Out='G';
        elseif char1=='U' Out='C';
        elseif char1=='G' Out='A';
        elseif char1=='C' Out='U'; 
        end
    case 'C'    
        if char1=='A' Out='C';
        elseif char1=='U' Out='G';
        elseif char1=='G' Out='U';
        elseif char1=='C' Out='A';
        end
end
end
%% 子函数 RNA同或运算
% RNA同或运算规则
%? A U G C
% A A U G C
% U U A C G
% G G C A T
% C C G U A
function Out=RNA_xnor(char1,char2)
switch char2
    case 'A'
        if char1=='A' Out='U';
        elseif char1=='U' Out='A';
        elseif char1=='G' Out='C';
        elseif char1=='C' Out='G';
        end
    case 'U'  
        Out=char1;
    case 'G'
        if char1=='A' Out='C';
        elseif char1=='U' Out='G';
        elseif char1=='G' Out='U';
        elseif char1=='C' Out='A'; 
        end
    case 'C'    
        if char1=='A' Out='G';
        elseif char1=='U' Out='C';
        elseif char1=='G' Out='A';
        elseif char1=='C' Out='U';
        end
end
end
% DNA编码和解码方式采用论文：2017-Chinese Physics B-
% A novel color image encryption scheme using fractional-order hyperchaotic system and DNA sequence operations.pdf
% by whp 2018.4.2-OK
function B=RNA_Dyn_Decode(array,num)
[m,n]=size(array);
for i=1:m
    for j=1:n
        if j/8==fix(j/8) 
            switch num(i,j/8)
                case 1       
                    for j1=j-7:j
                        if     array(i,j1)=='A' A(i,j1)=0;
                        elseif array(i,j1)=='C' A(i,j1)=1;
                        elseif array(i,j1)=='G' A(i,j1)=2;
                        elseif array(i,j1)=='U' A(i,j1)=3;      
                        end
                    end
                case 2       
                    for j1=j-7:j
                        if     array(i,j1)=='A' A(i,j1)=0;                             
                        elseif array(i,j1)=='G' A(i,j1)=1;
                        elseif array(i,j1)=='C' A(i,j1)=2;
                        elseif array(i,j1)=='U' A(i,j1)=3;         
                        end
                    end   
                case 3       
                    for j1=j-7:j
                        if     array(i,j1)=='U' A(i,j1)=0;                             
                        elseif array(i,j1)=='C' A(i,j1)=1;
                        elseif array(i,j1)=='G' A(i,j1)=2;
                        elseif array(i,j1)=='A' A(i,j1)=3;         
                        end
                    end
                case 4       
                    for j1=j-7:j
                        if     array(i,j1)=='U' A(i,j1)=0;                             
                        elseif array(i,j1)=='G' A(i,j1)=1;
                        elseif array(i,j1)=='C' A(i,j1)=2;
                        elseif array(i,j1)=='A' A(i,j1)=3;        
                        end
                    end  
                case 5       
                    for j1=j-7:j
                        if     array(i,j1)=='G' A(i,j1)=0;                             
                        elseif array(i,j1)=='U' A(i,j1)=1;
                        elseif array(i,j1)=='A' A(i,j1)=2;
                        elseif array(i,j1)=='C' A(i,j1)=3;       
                        end
                    end
                case 6       
                    for j1=j-7:j
                        if     array(i,j1)=='G' A(i,j1)=0;                             
                        elseif array(i,j1)=='A' A(i,j1)=1;
                        elseif array(i,j1)=='U' A(i,j1)=2;
                        elseif array(i,j1)=='C' A(i,j1)=3;        
                        end
                    end   
                case 7       
                    for j1=j-7:j
                        if     array(i,j1)=='C' A(i,j1)=0;                             
                        elseif array(i,j1)=='U' A(i,j1)=1;
                        elseif array(i,j1)=='A' A(i,j1)=2;
                        elseif array(i,j1)=='G' A(i,j1)=3;       
                        end
                    end
                case 8       
                    for j1=j-7:j
                        if     array(i,j1)=='C' A(i,j1)=0;                             
                        elseif array(i,j1)=='A' A(i,j1)=1;
                        elseif array(i,j1)=='U' A(i,j1)=2;
                        elseif array(i,j1)=='G' A(i,j1)=3;         
                        end
                    end                     
            end
        end
    end
end

for i=1:m
    for j=1:n/4
        B(i,j)=A(i,4*(j-1)+1)*64+A(i,4*(j-1)+2)*16+A(i,4*(j-1)+3)*4+A(i,4*(j-1)+4);
    end
end
end
%% 比特操作扩散子函数
function C = ImageSub(P,S,para)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% This function is to bit manipulation diffusion 
% P: input image
% S: chaotic sequence
% para: operation type, 'en' or 'de'
% C: output image
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if max(P(:))<2
    S(:,:) = mod(S(:,:),2);
end
[r,c] = size(P);
C = zeros(r,c);
switch para
    case 'en'
        for m = 1:r
            for n = 1:c
                if m ==1 && n == 1
                    C(m,n) = bitxor(P(m,n),bitxor(P(r,c),S(m,n)));
                elseif n == 1
                    C(m,n) = bitxor(P(m,n),bitxor(C(m-1,c),S(m,n)));
                else
                    C(m,n) = bitxor(P(m,n),bitxor(C(m,n-1),S(m,n)));
                end
            end
        end
    case 'de'
        for m = r:-1:1
            for n = c:-1:1
                if m == 1&& n == 1
                    C(m,n) = bitxor(P(m,n),bitxor(C(r,c),S(m,n)));
                elseif n == 1
                    C(m,n) = bitxor(P(m,n),bitxor(P(m-1,c),S(m,n)));
                else
                    C(m,n) = bitxor(P(m,n),bitxor(P(m,n-1),S(m,n)));
                end
            end
        end
end
end