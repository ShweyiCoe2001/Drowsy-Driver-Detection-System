% train_driver_state.m
clc; clear; close all;

fprintf('Loading dataset...\n');
imds = imageDatastore('dataset', ...
    'IncludeSubfolders', true, ...
    'LabelSource', 'foldernames');

fprintf('Resizing and augmenting images...\n');
augimds = augmentedImageDatastore([64 64], imds);

fprintf('Building CNN...\n');
layers = [
    imageInputLayer([64 64 3])
    convolution2dLayer(3,16,'Padding','same')
    batchNormalizationLayer
    reluLayer
    maxPooling2dLayer(2,'Stride',2)
    convolution2dLayer(3,32,'Padding','same')
    batchNormalizationLayer
    reluLayer
    maxPooling2dLayer(2,'Stride',2)
    convolution2dLayer(3,64,'Padding','same')
    batchNormalizationLayer
    reluLayer
    fullyConnectedLayer(numel(categories(imds.Labels)))
    softmaxLayer
    classificationLayer
];

options = trainingOptions('adam', ...
    'MaxEpochs',15, ...
    'MiniBatchSize',32, ...
    'Plots','training-progress', ...
    'Verbose',false);

fprintf('Training model...\n');
net = trainNetwork(augimds, layers, options);

save('driver_state_cnn.mat','net');
fprintf('✅ Model trained and saved as driver_state_cnn.mat\n');

