function out = module3_scale(I, sx, sy)
if nargin<3, sy=sx; end
if ~isfloat(I), I = im2double(I); end
out = imresize(I, [round(size(I,1)*sy) round(size(I,2)*sx)], 'bilinear');
end
