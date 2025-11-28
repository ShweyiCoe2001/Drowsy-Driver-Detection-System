function main_gui()
  % === Main Figure ===
  fig = figure('Name','Drowsy Driver Detection System by One And Two',...
               'NumberTitle','off','Position',[100,100,950,600],...
               'MenuBar','none','Resize','off');

  % === Title Text ===
  uicontrol('Style','text',...
            'String','Drowsy Driver Detection System by One And Two',...
            'FontSize',14,'FontWeight','bold',...
            'Position',[150,550,650,30],...
            'BackgroundColor',[0.9 0.9 0.9]);

  % === Control Buttons ===
  uicontrol('Style','pushbutton','String','Load Image',...
            'Position',[50,500,120,40],'Callback',@load_cb);
  uicontrol('Style','pushbutton','String','Enhance (Module1)',...
            'Position',[200,500,150,40],'Callback',@enhance_cb);
  uicontrol('Style','pushbutton','String','Segment/Edge (Module2)',...
            'Position',[380,500,180,40],'Callback',@seg_cb);
  uicontrol('Style','pushbutton','String','Transform (Module3)',...
            'Position',[590,500,150,40],'Callback',@trans_cb);
  uicontrol('Style','pushbutton','String','Predict State (Module4)',...
            'Position',[770,500,150,40],'Callback',@predict_cb);

  % === Axes panel (results display) ===
  resultPanel = uipanel('Parent',fig,'Units','pixels','Position',[50,50,850,430]);

  % Store shared data
  data.panel = resultPanel;
  data.img = [];
  guidata(fig, data);
end

% ---------------- Load Image ----------------
function load_cb(src,~)
  d = guidata(src);
  [f,p] = uigetfile({'*.png;*.jpg;*.bmp','Images'}, 'Select an image');
  if isequal(f,0), return; end

  I = imread(fullfile(p,f));
  d.img = I;

  delete(get(d.panel,'Children'));
  ax = axes('Parent',d.panel,'Units','normalized','Position',[0,0,1,1]);
  imshow_oct(I);
  title('Loaded Image');

  guidata(src, d);
end

% ---------------- Enhancement Module ----------------
function enhance_cb(src,~)
  d = guidata(src);
  if isempty(d.img)
    errordlg('Please load an image first.'); return;
  end

  I = d.img;
  if size(I,3) == 3, G = rgb2gray(I); else G = I; end
  G = im2double(G);

  He = module1_hist_eq(G);
  Hm = module1_median(G, 3);

  delete(get(d.panel,'Children'));
  panelPos = get(d.panel,'Position');
  w = panelPos(3)/3; h = panelPos(4);

  axes('Parent',d.panel,'Units','pixels','Position',[0,0,w,h]);
  imshow_oct(G); title('Original');

  axes('Parent',d.panel,'Units','pixels','Position',[w,0,w,h]);
  imshow_oct(He); title('Histogram Equalized');

  axes('Parent',d.panel,'Units','pixels','Position',[2*w,0,w,h]);
  imshow_oct(Hm); title('Median Filtered');
end

% ---------------- Segmentation Module ----------------
function seg_cb(src,~)
  d = guidata(src);
  if isempty(d.img)
    errordlg('Please load an image first.'); return;
  end

  I = d.img;
  if size(I,3) == 3, G = rgb2gray(I); else G = I; end
  G = im2double(G);

  bw = module2_otsu(G);
  edges_s = module2_sobel(G);

  delete(get(d.panel,'Children'));
  panelPos = get(d.panel,'Position');
  w = panelPos(3)/3; h = panelPos(4);

  axes('Parent',d.panel,'Units','pixels','Position',[0,0,w,h]);
  imshow_oct(G); title('Original');

  axes('Parent',d.panel,'Units','pixels','Position',[w,0,w,h]);
  imshow_oct(bw); title('Otsu Threshold');

  axes('Parent',d.panel,'Units','pixels','Position',[2*w,0,w,h]);
  imshow_oct(edges_s); title('Sobel Edges');
end

% ---------------- Transformation Module ----------------
function trans_cb(src,~)
  d = guidata(src);
  if isempty(d.img)
    errordlg('Please load an image first.'); return;
  end

  I = d.img;
  if size(I,3) == 3, G = rgb2gray(I); else G = I; end
  G = im2double(G);

  R = module3_rotate(G, 15);
  S = module3_scale(G, 1.5, 1.5);

  delete(get(d.panel,'Children'));
  panelPos = get(d.panel,'Position');
  w = panelPos(3)/3; h = panelPos(4);

  axes('Parent',d.panel,'Units','pixels','Position',[0,0,w,h]);
  imshow_oct(G); title('Original');

  axes('Parent',d.panel,'Units','pixels','Position',[w,0,w,h]);
  imshow_oct(R); title('Rotated 15°');

  axes('Parent',d.panel,'Units','pixels','Position',[2*w,0,w,h]);
  imshow_oct(S); title('Scaled x1.5');
end

% ---------------- Prediction Module (NEW) ----------------
function predict_cb(src,~)
  d = guidata(src);
  if isempty(d.img)
    errordlg('Please load an image first.'); return;
  end

  I = d.img;
  try
      [label, score] = module4_predict(I);

      delete(get(d.panel,'Children'));
      ax = axes('Parent',d.panel,'Units','normalized','Position',[0,0,1,1]);
      imshow_oct(I);
      title(sprintf('Predicted: %s (%.2f%%)', char(label), score*100));
  catch ME
      errordlg(['Prediction failed: ' ME.message]);
  end
end

% ---------------- Helper: Display Image ----------------
function imshow_oct(I)
  if isa(I,'double') && max(I(:)) <= 1
    imagesc(I); axis image off; colormap gray;
  else
    imshow(I);
  end
end

% ---------------- Module1: Enhancement ----------------
function out = module1_hist_eq(I)
  out = histeq(I);
end

function out = module1_median(I, k)
  out = medfilt2(I,[k k]);
end

% ---------------- Module2: Segmentation ----------------
function out = module2_otsu(I)
  level = graythresh(I);
  out = im2bw(I, level);
end

function out = module2_sobel(I)
  out = edge(I,'sobel');
end

% ---------------- Module3: Transformation ----------------
function out = module3_rotate(I, angle)
  out = imrotate(I, angle, 'bilinear', 'crop');
end

function out = module3_scale(I, sx, sy)
  out = imresize(I,[round(size(I,1)*sy), round(size(I,2)*sx)]);
end

% ---------------- Module4: Driver State Prediction ----------------
function [label, score] = module4_predict(I)
  % Load trained CNN model
  if ~isfile('driver_state_cnn.mat')
      error('Trained model "driver_state_cnn.mat" not found. Run train_driver_state.m first.');
  end
  S = load('driver_state_cnn.mat');
  net = S.net;

  % Preprocess
  Iprep = im2double(imresize(I, [64 64]));

  % Predict
  [label, scores] = classify(net, Iprep);
  score = max(scores);
end

