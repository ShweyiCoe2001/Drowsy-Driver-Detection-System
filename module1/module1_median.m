function out = module1_median(I, k)
if nargin<2, k=3; end
out = medfilt2(I, [k k]);
end
