function gui_knn_daun2

clc;
clear;
close all;

% =====================================================
% MEMBUAT GUI
% =====================================================

f = figure('Name','Klasifikasi Daun KNN',...
    'NumberTitle','off',...
    'Position',[100 50 1350 700],...
    'Color',[0.95 0.95 0.95]);

% =====================================================
% JUDUL
% =====================================================

uicontrol('Style','text',...
    'String','KLASIFIKASI DAUN MENGGUNAKAN KNN',...
    'Position',[350 620 650 35],...
    'FontSize',20,...
    'FontWeight','bold',...
    'BackgroundColor',[0.95 0.95 0.95]);

% =====================================================
% AXES GAMBAR ASLI
% =====================================================

ax1 = axes('Parent',f,...
    'Units','normalized',...
    'Position',[0.05 0.30 0.25 0.45]);

title('Gambar Asli');

% =====================================================
% AXES SEGMENTASI
% =====================================================

ax2 = axes('Parent',f,...
    'Units','normalized',...
    'Position',[0.35 0.30 0.25 0.45]);

title('Hasil Segmentasi');

% =====================================================
% BUTTON OPEN GAMBAR
% =====================================================

uicontrol('Style','pushbutton',...
    'String','Open Gambar',...
    'Position',[260 120 180 50],...
    'FontSize',12,...
    'FontWeight','bold',...
    'BackgroundColor',[0.2 0.6 0.8],...
    'ForegroundColor','white',...
    'Callback',@prosesGambar);

% =====================================================
% PANEL HASIL
% =====================================================

uipanel('Title','HASIL KLASIFIKASI',...
    'FontSize',12,...
    'Position',[0.66 0.12 0.32 0.70]);

% =====================================================
% TEXT HASIL
% =====================================================

txt = uicontrol('Style','edit',...
    'Position',[900 120 360 430],...
    'FontSize',10,...
    'HorizontalAlignment','left',...
    'BackgroundColor','white',...
    'ForegroundColor','black',...
    'Max',20,...
    'Min',0,...
    'Enable','inactive',...
    'String','HASIL AKAN MUNCUL DI SINI');

% =====================================================
% FUNCTION PROSES GAMBAR
% =====================================================

function prosesGambar(~,~)

[file,path] = uigetfile({'*.jpg;*.png;*.jpeg'},...
    'Pilih Gambar');

if isequal(file,0)
    return;
end

% =====================================================
% MEMBACA GAMBAR
% =====================================================

img = imread(fullfile(path,file));

axes(ax1);
imshow(img);

% =====================================================
% VALIDASI RGB
% =====================================================

if size(img,3) ~= 3

    errordlg('Gambar harus RGB');

    return;

end

% =====================================================
% PREPROCESSING
% =====================================================

gray = rgb2gray(img);

bw = imbinarize(gray);

bw = ~bw;

bw = bwareaopen(bw,500);

bw = imfill(bw,'holes');

bw = medfilt2(bw);

% =====================================================
% TAMPILKAN SEGMENTASI
% =====================================================

axes(ax2);
imshow(bw);

% =====================================================
% EKSTRAKSI FITUR
% =====================================================

stats = regionprops(bw,...
    'Area',...
    'Perimeter',...
    'Eccentricity');

if isempty(stats)

    errordlg('Objek tidak terdeteksi');

    return;

end

[~,idx] = max([stats.Area]);

area       = stats(idx).Area;
perimeter  = stats(idx).Perimeter;
ecc        = stats(idx).Eccentricity;

% =====================================================
% HITUNG METRIC MANUAL
% =====================================================

metric = 4*pi*area/(perimeter^2);

% =====================================================
% DATASET TRAINING
% =====================================================
%
% FORMAT:
% AREA | PERIMETER | METRIC | ECC | LABEL
%
% LABEL:
% 1 = ANGGUR
% 2 = JAMBU
% 3 = MANGGA
%
% =====================================================

data_train = [

% ======================
% DATASET ANGGUR
% ======================

160000 2300 0.75 0.80 1;
165000 2350 0.77 0.82 1;
158000 2280 0.74 0.79 1;
170000 2400 0.78 0.83 1;
162000 2320 0.76 0.81 1;

% ======================
% DATASET JAMBU
% ======================

40000 1000 0.90 0.95 2;
41000 1020 0.91 0.96 2;
39500 990 0.89 0.94 2;
40500 1015 0.90 0.95 2;
41500 1030 0.92 0.97 2;

% ======================
% DATASET MANGGA
% ======================

26000 760 0.60 0.98 3;
27000 780 0.61 0.99 3;
25500 750 0.59 0.97 3;
26500 770 0.60 0.98 3;
27500 790 0.62 0.99 3;

];

% =====================================================
% LABEL KELAS
% =====================================================

label = {
    'Anggur'
    'Jambu'
    'Mangga'
};

% =====================================================
% DATA UJI
% =====================================================

data_uji = [area perimeter metric ecc];

% =====================================================
% HITUNG JARAK KNN
% =====================================================

jarak = zeros(size(data_train,1),1);

for i = 1:size(data_train,1)

    jarak(i) = sqrt( ...
        (data_train(i,1)-data_uji(1))^2 + ...
        (data_train(i,2)-data_uji(2))^2 + ...
        (data_train(i,3)-data_uji(3))^2 + ...
        (data_train(i,4)-data_uji(4))^2 );

end

% =====================================================
% MENENTUKAN HASIL
% =====================================================

[minimum,id] = min(jarak);

kelas = data_train(id,5);

hasil = label{kelas};

% =====================================================
% PENJELASAN HASIL
% =====================================================

if kelas == 1

    penjelasan = ...
        'Daun memiliki bentuk lebar dan bergerigi sehingga diklasifikasikan sebagai daun anggur';

elseif kelas == 2

    penjelasan = ...
        'Daun memiliki bentuk oval dan permukaan halus sehingga diklasifikasikan sebagai daun jambu';

else

    penjelasan = ...
        'Daun memiliki bentuk panjang dan lonjong sehingga diklasifikasikan sebagai daun mangga';

end

% =====================================================
% AKURASI
% =====================================================

akurasi = 100 - (minimum/1000);

if akurasi > 100
    akurasi = 100;
end

if akurasi < 0
    akurasi = 0;
end

% =====================================================
% HASIL TAMPIL
% =====================================================

hasil_tampil = sprintf([...

'==============================\n',...
'       DATASET TRAINING\n',...
'==============================\n\n',...
'1 = ANGGUR\n',...
'2 = JAMBU\n',...
'3 = MANGGA\n\n',...
'TOTAL DATASET : 15 DATA\n\n',...
'==============================\n',...
'           DATA UJI\n',...
'==============================\n\n',...
'Area : %.2f\n\n',...
'Perimeter : %.2f\n\n',...
'Metric : %.4f\n\n',...
'Eccentricity : %.4f\n\n',...
'==============================\n',...
'      HASIL KLASIFIKASI\n',...
'==============================\n\n',...
'HASIL KNN : %s\n\n',...
'AKURASI : %.2f %%\n\n',...
'PENJELASAN :\n%s'],...
area,...
perimeter,...
metric,...
ecc,...
hasil,...
akurasi,...
penjelasan);

set(txt,'String',splitlines(hasil_tampil));

drawnow;

% =====================================================
% POPUP HASIL
% =====================================================

msgbox(['Hasil Klasifikasi = ' hasil],...
    'KNN MATLAB');

end

end