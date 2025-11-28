function main_gui_fullModules()
% ============================================================
% Drowsy Driver Detection System — Full Modules Version
% Shows all filters/methods/transforms in 2x3 grid layouts
% ============================================================

fig = figure('Name','Drowsy Driver Detection System (Full Modules View)',...
             'NumberTitle','off','Position',[100,100,950,600],...
             'MenuBar','none','Resize','off','Color',[0.95 0.95 0.95]);

uicontrol('Style','text','String','Drowsy Driver Detection System — Full Modules View',...
          'FontSize',14,'FontWeight','bold','BackgroundColor',[0.95 0.95 0.95],...
          'Position',[150,550,650,30]);

uicontrol('Style','pushbutton','String','Load Image',...
          'Position',[50,500,120,40],'Callback',@load_cb);
uicontrol('Style','pushbutton','String','Enhancement (All)',...
          'Position',[200,500,160,40],'Callback',@enhance_cb);
uicontrol('Style','pushbutton','String','Segmentation (All)',...
          'Position',[390,500,180,40],'Callback',@segment_cb);
uicontrol('Style','pushbutton','String','Transformation (All)',...
          'Position',[600,500,180,40],'Callback',@transform_cb);

resultPanel = uipanel('Parent',fig,'Units','pixels','Position',[50,50,850,430]);
data.panel = resultPanel; data.img = [];
guidata(fig,data);
end

% ============================================================
% LOAD IMAGE
% ============================================================
function load_cb(src,~)
d = guidata(src);
[f,p] = uigetfile({'*.png;*.jpg;*.jpeg;*.bmp','Images'},'Select an image');
if isequal(f,0), return; end
I = imread(fullfile(p,f));
d.img = I;
delete(get(d.panel,'Children'));
ax = axes('Parent',d.panel,'Units','normalized','Position',[0,0,1,1]);
imshow_oct(I); title('Loaded Image');
guidata(src,d);
end

% ============================================================
% MODULE 1 — ENHANCEMENT
% ============================================================
function enhance_cb(src,~)
d = guidata(src);
if isempty(d.img), errordlg('Please load an image first.'); return; end
I = prepare_gray(d.img);

% --- Call your module1 functions ---
brightContrast = module1.module1_bright_contrast(I,1.1,0.05);
histEq = module1.module1_hist_eq(I);
histMatch = module1.module1_hist_match(I,histEq);
meanF = module1.module1_mean(I,3);
medianF = module1.module1_median(I,3);
lapSharp = module1.module1_laplacian_sharp(I);

imgs = {I, brightContrast, histEq, histMatch, meanF, lapSharp};
titles = {'Original','Bright/Contrast','Hist Eq','Hist Match','Mean','Laplacian Sharp'};
show_grid(d.panel, imgs, titles);
end

% ============================================================
% MODULE 2 — SEGMENTATION
% ============================================================
function segment_cb(src,~)
d = guidata(src);
if isempty(d.img), errordlg('Please load an image first.'); return; end
I = prepare_gray(d.img);

% --- Call your module2 functions ---
otsuBW = module2.module2_otsu(I);
sobelE = module2.module2_sobel(I);
prewittE = module2.module2_prewitt(I);
cannyE = module2.module2_canny(I);
morphE = module2.module2_morph_ops(cannyE);
regionGrow = module2.module2_region_growing(I,0.5); % example seed

imgs = {I, otsuBW, sobelE, prewittE, cannyE, morphE};
titles = {'Original','Otsu','Sobel','Prewitt','Canny','MorphOps'};
show_grid(d.panel, imgs, titles);
end

% ============================================================
% MODULE 3 — TRANSFORMATION
% ============================================================
function transform_cb(src,~)
d = guidata(src);
if isempty(d.img), errordlg('Please load an image first.'); return; end
I = prepare_gray(d.img);

% --- Call your module3 functions ---
rot = module3.module3_rotate(I,15);
scale = module3.module3_scale(I,1.5,1.5);
trans = module3.module3_translate(I,20,15);
affine = module3.module3_affine_transform(I,[1 0.3 0; 0 1 0; 0 0 1]);
interpBilinear = module3.module3_interp_bilinear(I,2);
radialCorr = module3.module3_radial_correction(I);

imgs = {I, rot, scale, trans, affine, interpBilinear};
titles = {'Original','Rotate','Scale','Translate','Affine','Bilinear Interp'};
show_grid(d.panel, imgs, titles);
end

% ============================================================
% HELPERS
% ============================================================
function I = prepare_gray(I)
if size(I,3)==3, I = rgb2gray(I); end
I = im2double(I);
end

function show_grid(parent, imgs, titles)
delete(get(parent,'Children'));
rows = 2; cols = 3;
panelPos = get(parent,'Position');
w = panelPos(3)/cols; h = panelPos(4)/rows;
for i = 1:min(6,numel(imgs))
    r = ceil(i/cols);
    c = mod(i-1,cols);
    axes('Parent',parent,'Units','pixels','Position',[c*w, panelPos(4)-r*h, w, h]);
    imshow_oct(imgs{i}); title(titles{i});
end
end

