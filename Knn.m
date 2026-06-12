clc;
clear;
close all;

% Data training
% Format:
% [Area  Perimeter  Kelas]

data_train = [
553588   3139   1;   % Jambu
442206   3053   2;   % Kedondong
1108448  4449   3;   % Durian
];

% Label kelas
label = {'Jambu','Kedondong','Durian'};

% Contoh data uji
data_uji = [135109 2213];

% Hitung jarak Euclidean
jarak = zeros(size(data_train,1),1);

for i = 1:size(data_train,1)

    jarak(i) = sqrt( ...
        (data_train(i,1)-data_uji(1))^2 + ...
        (data_train(i,2)-data_uji(2))^2 );

end

% Cari jarak terkecil
[~,idx] = min(jarak);

% Hasil klas