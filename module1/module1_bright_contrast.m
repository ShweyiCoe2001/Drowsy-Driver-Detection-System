function out = module1_bright_contrast(I, a, b)
% Apply linear gray-level transform out = a*I + b (a = contrast, b = brightness)
if ~isfloat(I), I = im2double(I); end
out = a*I + b;
out = min(max(out,0),1);
end
