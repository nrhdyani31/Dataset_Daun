clc; clear;

kelas = {'Jambu','Kedondong','durian'};

data = {};

for k = 1:length(kelas)

    folder = fullfile('Data_Training',kelas{k});

    files = [dir(fullfile(folder,'*.jpg')); ...
         dir(fullfile(folder,'*.jpeg'))];
    
    for i = 1:length(files)

        namaFile = fullfile(folder,files(i).name);

        fitur = ekstrakFitur(namaFile);

        data(end+1,:) = { ...
            fitur(1), ...
            fitur(2), ...
            fitur(3), ...
            fitur(4), ...
            kelas{k} };

    end
end

T = cell2table(data,...
    'VariableNames',...
    {'Perimeter','Area','Mean','Eccentricity','Kelas'});

writetable(T,'dataset.xlsx');

disp('Dataset berhasil dibuat');