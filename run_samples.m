% Generate and save a couple of sample images used for testing
pkg load image; % ensure image pkg loaded if available
sampdir = 'samples';
if ~exist(sampdir, 'dir')
  mkdir(sampdir);
end

I = zeros(200,300);
I(40:160,60:240) = 1;
I = imgaussfilt(I,1); % if unavailable, use imfilter fallback
imwrite(I, fullfile(sampdir,'sample_face_like.png'));

% synthetic gradient and noise
G = repmat(linspace(0,1,400),200,1);
N = imnoise(uint8(255*G),'salt & pepper',0.02);
imwrite(N, fullfile(sampdir,'sample_gradient_noise.png'));

disp('Sample images created in samples/ folder.');
