function out = module3_interp_nn(I, new_h, new_w)
% nearest neighbor resize
[M,N,~] = size(I);
scale_x = new_w / N; scale_y = new_h / M;
[xq,yq] = meshgrid( (1:new_w)/scale_x, (1:new_h)/scale_y );
xq = round(xq); yq = round(yq);
xq = min(max(xq,1),N); yq = min(max(yq,1),M);
out = I(sub2ind([M N], yq(:), xq(:)));
out = reshape(out, [new_h new_w size(I,3)]);
end
