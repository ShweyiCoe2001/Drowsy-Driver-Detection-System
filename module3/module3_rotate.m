function out = module3_rotate(I, deg)
if ~isfloat(I), I = im2double(I); end
out = imrotate(I, deg, 'bilinear', 'crop');
end
