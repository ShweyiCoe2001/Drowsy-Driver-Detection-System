function out = module2_morph_ops(bw, op, se_size)
if nargin<3, se_size=3; end
se = strel('square', se_size);
switch lower(op)
case 'dilate'
  out = imdilate(bw, se);
case 'erode'
  out = imerode(bw, se);
case 'open'
  out = imopen(bw, se);
case 'close'
  out = imclose(bw, se);
otherwise
  error('Unknown operation');
end
end
