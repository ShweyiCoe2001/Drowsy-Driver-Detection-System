function out = module3_translate(I, tx, ty)
if ~isfloat(I), I = im2double(I); end
tform = [1 0 0; 0 1 0; tx ty 1];
% use imwarp alternative for compatibility
out = imtranslate(I, [ty tx]);
end
