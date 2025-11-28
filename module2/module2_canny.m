function out = module2_canny(I)
% Wrapper around edge (canny) - requires image pkg
pkg load image;
if size(I,3)==3, I = rgb2gray(I); end
I = im2uint8(I);
out = edge(I,'canny');
end
