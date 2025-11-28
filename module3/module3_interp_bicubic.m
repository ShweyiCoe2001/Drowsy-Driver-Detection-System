function out = module3_interp_bicubic(I, new_h, new_w)
out = imresize(I, [new_h new_w], 'bicubic');
end
