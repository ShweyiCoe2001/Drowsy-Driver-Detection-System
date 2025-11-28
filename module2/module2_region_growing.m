function bw = module2_region_growing(I, seed, tol)
% Simple region growing for grayscale images
if nargin<3, tol=0.05; end
if size(I,3)==3, I = rgb2gray(I); end
I = im2double(I);
[M,N]=size(I);
bw = false(M,N);
sx = seed(1); sy = seed(2);
mean_val = I(sx,sy);
stack = [sx sy];
while ~isempty(stack)
  p = stack(end,:); stack(end,:)=[];
  x=p(1); y=p(2);
  if x<1||x>M||y<1||y>N, continue; end
  if bw(x,y), continue; end
  if abs(I(x,y)-mean_val) <= tol
    bw(x,y)=true;
    % push neighbors
    stack(end+1,:) = [x+1 y];
    stack(end+1,:) = [x-1 y];
    stack(end+1,:) = [x y+1];
    stack(end+1,:) = [x y-1];
  end
end
end
