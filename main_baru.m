%% ============================================================
%  SISTEM KLASIFIKASI DAUN - Jambu, Kedondong, DURIAN
%  Data Latih : 20 daun × 2 sisi = 40 foto per kelas
%  Data Uji   : 4 daun  × 2 sisi = 8  foto per kelas
%  Algoritma  : KNN (K=3)
%% ============================================================

clc; clear; close all;

fprintf('==============================================\n');
fprintf('  SISTEM KLASIFIKASI DAUN TANAMAN\n');
fprintf('  Jambu | Kedondong | Durian\n');
fprintf('  Latih : 20 daun x 2 sisi = 40 foto/kelas\n');
fprintf('  Uji   :  4 daun x 2 sisi =  8 foto/kelas\n');
fprintf('==============================================\n\n');

kelas = {'Jambu','Kedondong','Durian'};
trainPath = 'Data_Training/';
testPath  = 'Data_Uji/';

%% ---- 1. LOAD DATA LATIH ----
fprintf('[PROSES] Memuat data latih...\n');
X_train = []; Y_train = [];

for k = 1:length(kelas)
    folder = fullfile(trainPath, kelas{k});
    files  = [dir(fullfile(folder,'*.jpg'));
              dir(fullfile(folder,'*.jpeg'));
              dir(fullfile(folder,'*.png'))];
    fprintf('  [Train] %-10s : %d foto (target: 40)\n', kelas{k}, length(files));
    for i = 1:length(files)
        try
            namaFile = fullfile(folder, files(i).name);
         X_train = [X_train; ekstrakFitur(namaFile)];
         Y_train = [Y_train; k];

        catch
            fprintf('    [SKIP] %s\n', files(i).name);
        end
    end
end

%% ---- 2. LOAD DATA UJI ----
fprintf('\n[PROSES] Memuat data uji...\n');
X_test = []; Y_test = []; namaUji = {};

for k = 1:length(kelas)
    folder = fullfile(testPath, kelas{k});
    files  = [dir(fullfile(folder,'*.jpg'));
              dir(fullfile(folder,'*.jpeg'));
              dir(fullfile(folder,'*.png'))];
    fprintf('  [Uji]   %-10s : %d foto (target: 8)\n', kelas{k}, length(files));
    for i = 1:length(files)
        try
            namaFile = fullfile(folder, files(i).name);
X_test = [X_test; ekstrakFitur(namaFile)];
            Y_test  = [Y_test; k];
            namaUji{end+1} = files(i).name;
        catch
            fprintf('    [SKIP] %s\n', files(i).name);
        end
    end
end

fprintf('\n[INFO] Total latih : %d sampel\n', length(Y_train));
fprintf('[INFO] Total uji   : %d sampel\n\n', length(Y_test));

%% ---- 3. NORMALISASI Z-SCORE ----
[X_train_norm, mu, sigma] = zscore(X_train);
sigma(sigma == 0) = 1;
X_test_norm = (X_test - mu) ./ sigma;
X_test_norm(isnan(X_test_norm)) = 0;

%% ---- 4. TRAINING KNN (K=3) ----
fprintf('[PROSES] Melatih model KNN...\n');
model = fitcknn(X_train_norm, Y_train, ...
    'NumNeighbors', 3, ...
    'Distance',     'euclidean', ...
    'Standardize',  false);
fprintf('[INFO] Model berhasil dilatih!\n\n');

%% ---- 5. PREDIKSI ----
Y_pred = predict(model, X_test_norm);

%% ---- 6. TABEL HASIL PER GAMBAR ----
fprintf('============================================================\n');
fprintf('  HASIL PREDIKSI DATA UJI\n');
fprintf('============================================================\n');
fprintf('  %-5s %-25s %-12s %-12s %-8s\n', 'No','File','Aktual','Prediksi','Status');
fprintf('  %s\n', repmat('-',1,65));

for i = 1:length(Y_test)
    if Y_pred(i) == Y_test(i)
        status = 'BENAR';
    else
        status = 'SALAH';
    end
    fprintf('  %-5d %-25s %-12s %-12s %s\n', ...
        i, namaUji{i}, kelas{Y_test(i)}, kelas{Y_pred(i)}, status);
end

%% ---- 7. METRIK EVALUASI ----
akurasi = sum(Y_pred == Y_test) / length(Y_test) * 100;
C = confusionmat(Y_test, Y_pred);

fprintf('\n============================================================\n');
fprintf('  RINGKASAN EVALUASI\n');
fprintf('============================================================\n');
fprintf('  Akurasi : %.2f%%  (%d benar dari %d data uji)\n', ...
    akurasi, sum(Y_pred==Y_test), length(Y_test));

fprintf('\n  Confusion Matrix:\n');
fprintf('  %-12s %-12s %-12s %-12s\n','','Mangga','Rambutan','Durian');
for i = 1:3
    fprintf('  %-12s ', kelas{i});
    fprintf('%-12d ', C(i,:));
    fprintf('\n');
end

fprintf('\n  Metrik Per Kelas:\n');
fprintf('  %-12s %-12s %-12s %-12s\n','Kelas','Precision','Recall','F1-Score');
for i = 1:3
    TP = C(i,i);
    FP = sum(C(:,i)) - TP;
    FN = sum(C(i,:)) - TP;
    pr = TP / (TP + FP + eps);
    re = TP / (TP + FN + eps);
    f1 = 2*pr*re / (pr + re + eps);
    fprintf('  %-12s %-12.4f %-12.4f %-12.4f\n', kelas{i}, pr, re, f1);
end
fprintf('============================================================\n\n');

%% ---- 8. VISUALISASI ----
figure('Name','Klasifikasi Daun','Position',[50 50 1300 520]);

warna = [0.2 0.75 0.2;   % hijau - jambu
         0.85 0.3 0.3;   % merah - kedondong
         0.95 0.75 0.1]; % kuning - durian

% --- Subplot 1: Confusion Matrix ---
subplot(1,3,1);
imagesc(C); colormap(gca, 'hot'); colorbar;
title('Confusion Matrix','FontSize',13,'FontWeight','bold');
xlabel('Prediksi'); ylabel('Aktual');
set(gca,'XTickLabel',kelas,'YTickLabel',kelas,'FontSize',11);
xtickangle(15);
for ii = 1:3
    for jj = 1:3
        clr = 'white';
        if C(ii,jj) > max(C(:))*0.5, clr = 'black'; end
        text(jj, ii, num2str(C(ii,jj)), 'HorizontalAlignment','center', ...
            'Color',clr,'FontSize',16,'FontWeight','bold');
    end
end

% --- Subplot 2: Hasil tiap gambar uji ---
subplot(1,3,2);
hold on;
for k = 1:3
    idx_benar = (Y_test==k) & (Y_pred==k);
    idx_salah = (Y_test==k) & (Y_pred~=k);
    scatter(find(idx_benar), Y_pred(idx_benar), 90, warna(k,:), 'filled','DisplayName',[kelas{k} ' ✓']);
    if any(idx_salah)
        scatter(find(idx_salah), Y_pred(idx_salah), 90, 'rx', 'LineWidth',2.5,'DisplayName',[kelas{k} ' ✗']);
    end
end
yticks(1:3); yticklabels(kelas);
xlabel('Indeks Foto Uji'); ylabel('Prediksi');
title('Prediksi Tiap Foto Uji','FontSize',13,'FontWeight','bold');
legend('Location','best','FontSize',8);
grid on; xlim([0 length(Y_test)+1]); ylim([0.5 3.5]);

% --- Subplot 3: Akurasi per kelas ---
subplot(1,3,3);
acc_kelas = zeros(1,3);
for i = 1:3
    idx = Y_test == i;
    if sum(idx) > 0
        acc_kelas(i) = sum(Y_pred(idx)==i) / sum(idx) * 100;
    end
end
bh = bar(acc_kelas);
bh.FaceColor = 'flat';
for i = 1:3, bh.CData(i,:) = warna(i,:); end
set(gca,'XTickLabel',kelas,'FontSize',11);
ylabel('Akurasi (%)');
ylim([0 115]);
title(sprintf('Akurasi Per Kelas\n(Total: %.1f%%)', akurasi), ...
    'FontSize',13,'FontWeight','bold');
grid on;
for i = 1:3
    text(i, acc_kelas(i)+4, sprintf('%.0f%%',acc_kelas(i)), ...
        'HorizontalAlignment','center','FontSize',13,'FontWeight','bold');
end

sgtitle('Sistem Klasifikasi Daun - Jambu | Kedondong | Durian', ...
    'FontSize',15,'FontWeight','bold');

%% ---- 9. SIMPAN MODEL ----
save('model_klasifikasi_daun.mat','model','mu','sigma','kelas');
fprintf('[INFO] Model disimpan: model_klasifikasi_daun.mat\n');
fprintf('[SELESAI] Program selesai!\n');
