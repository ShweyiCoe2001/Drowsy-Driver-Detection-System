function out = module1_hist_eq(I)
% Simple histogram equalization for grayscale images
% Input: I in [0,1]
if ~isfloat(I), I = im2double(I); end
out = histeq(I);
end
