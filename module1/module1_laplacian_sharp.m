function out = module1_laplacian_sharp(I)
% Laplacian sharpening: out = I - alpha*L(I)
if ~isfloat(I), I = im2double(I); end
h = [0 -1 0; -1 4 -1; 0 -1 0];
L = imfilter(I, h, 'replicate');
out = I + L;
out = min(max(out,0),1);
end
