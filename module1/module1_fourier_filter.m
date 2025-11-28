function out = module1_fourier_filter(I, type, radius)
% type: 'low', 'high', or 'band'
% radius: scalar or [r_low r_high] for band
if size(I,3)==3, I = rgb2gray(I); end
I = im2double(I);
[M,N] = size(I);
F = fftshift(fft2(I));
[u,v] = meshgrid( (-floor(N/2)):(ceil(N/2)-1), (-floor(M/2)):(ceil(M/2)-1) );
D = sqrt(u.^2 + v.^2);
H = zeros(size(D));
if strcmp(type,'low')
  H = double(D <= radius);
elseif strcmp(type,'high')
  H = double(D >= radius);
elseif strcmp(type,'band')
  rl = radius(1); rh = radius(2);
  H = double((D>=rl)&(D<=rh));
else
  error('Unknown type');
end
G = H.*F;
g = real(ifft2(ifftshift(G)));
out = mat2gray(g);
end
