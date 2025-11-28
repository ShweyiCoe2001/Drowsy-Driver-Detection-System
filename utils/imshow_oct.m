function imshow_oct(I)
  % Lightweight imshow wrapper that works for grayscale and color in Octave
  if isa(I,'double') && max(I(:)) <= 1
    imagesc(I);
    axis image off;
    colormap gray;
  else
    imshow(I);
  end
end

