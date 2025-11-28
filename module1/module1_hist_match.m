function out = module1_hist_match(I, ref)
% Match histogram of I to reference image ref
if size(I,3)==3, I = rgb2gray(I); end
if size(ref,3)==3, ref = rgb2gray(ref); end
out = imhistmatch(im2uint8(I), im2uint8(ref));
out = im2double(out);
end
