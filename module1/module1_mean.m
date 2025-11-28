function out = module1_mean(I, k)
if nargin<2, k=3; end
h = fspecial('average', k);
out = imfilter(I, h, 'replicate');
end
