% gui_drowsy.m
% Simple Octave GUI to call Python inference and display result

function gui_drowsy()
  % Create figure
  fh = figure('Name', 'Drowsy Driver - Octave GUI', 'Position', [200 200 600 400]);

  % Axes for image preview
  ax = axes('Parent', fh, 'Units', 'pixels', 'Position', [20 80 560 280]);
  axis(ax, 'off');

  % Status text
  st = uicontrol('Style','text','Position',[20 20 400 40], ...
    'String','Status: Idle', 'FontSize', 12, 'HorizontalAlignment','left');

  % Load button
  uicontrol('Style','pushbutton','String','Load Image/Video','Position',[430 30 150 30],...
    'Callback', @(~,~)load_file_callback(ax));

  % Run inference button
  uicontrol('Style','pushbutton','String','Run Inference','Position',[430 70 150 30],...
    'Callback', @(~,~)run_infer_callback(st));

  % Nested callbacks

  function load_file_callback(ax)
    [fname, fpath] = uigetfile({'*.*','All Files (*.*)'},"Select image or video");
    if isequal(fname,0), return; end
    full = fullfile(fpath,fname);
    % try image first
    try
      img = imread(full);
      imshow(img, 'Parent', ax);
      setappdata(fh, 'last_input', full);
      set(st, 'String', ['Loaded: ' fname]);
    catch
      % if not image, show message (we still store file)
      setappdata(fh, 'last_input', full);
      set(st, 'String', ['Loaded file: ' fname ' (video or other)']);
      cla(ax);
    end
  end

  function run_infer_callback(st)
    last = getappdata(fh, 'last_input');
    if isempty(last)
      set(st, 'String', 'Please load an image or video first.');
      return;
    end
    set(st, 'String', 'Running inference...');
    drawnow();

    % Build command: python script writes status.json
    if ispc
      cmd = sprintf('python infer_drowsy.py --input "%s" --output status.json', last);
    else
      cmd = sprintf('python3 infer_drowsy.py --input ''%s'' --output status.json', last);
    end

    % Run python (blocking)
    [status, result] = system(cmd);
    if status ~= 0
      set(st, 'String', ['Error running inference: ' result]);
      return;
    end

    % Read status.json (simple)
    try
      fid = fopen('status.json','r');
      s = fread(fid, '*char')';
      fclose(fid);
      data = jsondecode(s);
      % Display short result
      txt = sprintf('Status: %s | Score: %.2f | Reason: %s', data.state, data.score, data.reason);
      set(st, 'String', txt);
    catch
      set(st, 'String', 'Inference finished but could not read status.json');
    end
  end
end

