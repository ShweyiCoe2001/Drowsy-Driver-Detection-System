function bw = module2_otsu(I)
if size(I,3)==3, I = rgb2gray(I); end
I = im2uint8(I);
level = graythresh(I/255); % returns normalized level
bw = im2bw(I, level);
end
