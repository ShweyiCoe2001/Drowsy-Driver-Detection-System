function T = module3_registration_basic(I1, I2)
% Basic translation-only registration using normalized cross-correlation
if size(I1,3)==3, I1 = rgb2gray(I1); end
if size(I2,3)==3, I2 = rgb2gray(I2); end
I1 = im2double(I1); I2 = im2double(I2);
c = normxcorr2(I1, I2);
[~,idx] = max(c(:));
[yx,xx] = ind2sub(size(c), idx);
offset = [yx - size(I1,1), xx - size(I1,2)];
T = offset;
end
