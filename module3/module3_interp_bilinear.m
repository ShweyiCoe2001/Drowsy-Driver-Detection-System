function out = module3_interp_bilinear(I, new_h, new_w)
out = imresize(I, [new_h new_w], 'bilinear');
end
