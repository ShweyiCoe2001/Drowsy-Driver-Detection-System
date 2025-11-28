function out = module2_prewitt(I)
if size(I,3)==3, I = rgb2gray(I); end
I = im2double(I);
Gx = [-1 0 1; -1 0 1; -1 0 1];
Gy = Gx';
Ix = imfilter(I, Gx, 'replicate');
Iy = imfilter(I, Gy, 'replicate');
out = sqrt(Ix.^2 + Iy.^2);
out = mat2gray(out);
end
