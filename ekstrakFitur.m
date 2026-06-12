function fitur = ekstrakFitur(namaFile)

img = imread(namaFile);

if size(img,3)==3
    grayImage = rgb2gray(img);
else
    grayImage = img;
end

bw = imbinarize(grayImage);

stats = regionprops(bw,'Area','Perimeter','Eccentricity');

[~,idx] = max([stats.Area]);

area = stats(idx).Area;
perimeter = stats(idx).Perimeter;
ecc = stats(idx).Eccentricity;

meanVal = mean(grayImage(bw));

fitur = [perimeter area meanVal ecc];

end