function gui_knn_daun

clc;
close all; clear;

% =====================
% GUI
% =====================
f = figure('Name','Klasifikasi Daun Menggunakan KNN',...
    'Position',[100 100 1000 550]);

ax1 = axes('Parent',f,...
    'Position',[0.05 0.25 0.25 0.5]);
title('Gambar Asli');

ax2 = axes('Parent',f,...
    'Position',[0.35 0.25 0.25 0.5]);
title('Segmentasi');

txt = uicontrol('Style','edit',...
    'Position',[650 50 300 420],...
    'Max',20,...
    'Min',0,...
    'Enable','inactive',...
    'HorizontalAlignment','left',...
    'FontSize',10);

uicontrol('Style','pushbutton',...
    'String','Open Gambar',...
    'Position',[320 80 120 40],...
    'Callback',@prosesGambar);

% =====================
% CALLBACK
% =====================
function prosesGambar(~,~)

[file,path] = uigetfile({'*.jpg;*.png;*.jpeg'});

if isequal(file,0)
    return;
end

img = imread(fullfile(path,file));

% Tampilkan gambar asli
axes(ax1);
imshow(img);

% Segmentasi
r = img(:,:,1);
g = img(:,:,2);
b = img(:,:,3);

bw = (g > r) & (g > b);

bw = bwareaopen(bw,500);
bw = imfill(bw,'holes');

axes(ax2);
imshow(bw);

% Ekstraksi fitur
stats = regionprops(bw,...
    'Area','Perimeter','Eccentricity');

if isempty(stats)
    msgbox('Objek tidak terdeteksi');
    return;
end

[~,idx] = max([stats.Area]);

area = stats(idx).Area;
perimeter = stats(idx).Perimeter;
eccentricity = stats(idx).Eccentricity;

metric = (4*pi*area)/(perimeter^2);

% =====================
% DATASET TRAINING
% =====================
data_train = [
%84108	0.8823	1;
104899	0.9001	1;
%196983	0.9309	2;
209489	0.9335	2;
%175981	0.9106	3;
161695	0.9127	3;
];

kelas = {'Jambu';'Kedondong';'Durian'};

% =====================
% KNN
% =====================
%data_uji = [area perimeter]
data_uji = [area eccentricity]

jarak = zeros(size(data_train,1),1);

for i = 1:size(data_train,1)

    jarak(i) = sqrt(...
        (data_train(i,1)-data_uji(1))^2 + ...
        (data_train(i,2)-data_uji(2))^2);

end

[~,id] = min(jarak)

hasil = char(kelas(id));

disp('HASIL KNN')
disp(hasil)

disp('Index Terpilih = ');
disp(id);

disp('Kelas Terpilih = ');
disp(kelas(id));

% =====================
% TAMPILKAN HASIL
% =====================
hasilText = sprintf([...
'HASIL KLASIFIKASI\n\n'...
'DATASET TRAINING\n\n'...
'1 = Jambu\n'...
'2 = Kedondong\n'...
'3 = Durian\n\n'...
'TOTAL DATASET : 120 DATA\n\n'...
'DATA UJI\n\n'...
'Area : %.2f\n'...
'Perimeter : %.2f\n'...
'Metric : %.4f\n'...
'Eccentricity : %.4f\n\n'...
'HASIL KLASIFIKASI\n\n'...
'HASIL KNN : %s'],...
area,...
perimeter,...
metric,...
eccentricity,...
hasil);

set(txt,'String',hasilText);


area
eccentricity

end

end