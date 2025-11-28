function [label, score] = module4_predict(I)
% Load trained network
load('driver_state_cnn.mat','net');

% Preprocess input
Iprep = im2double(imresize(I, [64 64]));

% Classify
[label, scores] = classify(net, Iprep);
score = max(scores);
end

