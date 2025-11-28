function mask = module2_color_segmentation(I, color, tol)
% color: [r g b] in [0,1], tol scalar
if nargin<3, tol=0.2; end
if size(I,3)==1, I = cat(3,I,I,I); end
I = im2double(I);
diff = sqrt( sum( (I - reshape(color,1,1,3)).^2, 3 ) );
mask = diff <= tol;
end
