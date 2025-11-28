function out = module3_affine_transform(I, A, t)
% A: 2x2 matrix, t: 2x1 translation
if ~isfloat(I), I = im2double(I); end
tform = maketform('affine',[A t; 0 0 1]);
out = imtransform(I, tform, 'bilinear');
end
