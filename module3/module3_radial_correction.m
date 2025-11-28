function out = module3_radial_correction(I, k1)
% Simple radial distortion correction using inverse mapping
if size(I,3)==3, C = rgb2gray(I); else C = I; end
[M,N] = size(C);
cx = N/2; cy = M/2;
[X,Y] = meshgrid(1:N,1:M);
x = (X - cx) / cx;
y = (Y - cy) / cy;
r2 = x.^2 + y.^2;
x_dist = x ./ (1 + k1*r2);
y_dist = y ./ (1 + k1*r2);
Xs = x_dist * cx + cx;
Ys = y_dist * cy + cy;
out = interp2(double(C), Xs, Ys, 'linear', 0);
out = mat2gray(out);
end
