function varargout = urnetav6x(varargin)
% URNETAV6X  URNETA urine sediment image analyser (GUIDE application).
%
%   Run URNETAV6X from this folder. The window lets the user load a folder
%   of microscope images (*.bmp) or capture frames from a USB microscope
%   camera, and counts four kinds of particles in the selected image:
%     RBC  red blood cells                      (circular Hough transform)
%     OXL  calcium oxalate crystals             (threshold + area filter)
%     EPC  epithelial cells                     (threshold + area filter)
%     LPD  lipid droplets                       (threshold + area filter)
%   Running totals over several images are kept and can be written, with
%   the patient's name and file number, to an Excel workbook.
%
%   Requires MATLAB with the Image Processing Toolbox. Camera capture
%   additionally needs the Image Acquisition Toolbox ('winvideo' adaptor),
%   and the Excel column auto-fit needs Windows with Microsoft Excel.
%
%   See also: GUIDE, GUIDATA, GUIHANDLES

% Last Modified by GUIDE v2.5 29-Aug-2015 16:39:35

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @urnetav6x_OpeningFcn, ...
                   'gui_OutputFcn',  @urnetav6x_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before urnetav6x is made visible.
function urnetav6x_OpeningFcn(hObject, eventdata, handles, varargin)
handles.output = hObject;
handles.cdir = pwd;
set(handles.listbox1,'enable','off');
handles.totalrbc = 0;
handles.totaloxl = 0;
handles.totalepc = 0;
handles.totallpd = 0;
axes(handles.axes2);
hold off;
% Logo panel: shows logoweb.jpg if it is present next to this file
% (the original company logo is not included in this repository).
logoFile = fullfile(fileparts(mfilename('fullpath')),'logoweb.jpg');
if exist(logoFile,'file')
    imshow(logoFile, 'InitialMagnification', 'fit');
else
    axis off;
end
axes(handles.axes1);
set(handles.listbox1,'string','');
cla;
guidata(hObject, handles);


% --- Outputs from this function are returned to the command line.
function varargout = urnetav6x_OutputFcn(hObject, eventdata, handles)
varargout{1} = handles.output;


% =====================================================================
%  Patient record: save totals to Excel
% =====================================================================

% --- Executes on button press in hastainp.
function hastainp_Callback(hObject, eventdata, handles)
save_patient_results(handles);

% --------------------------------------------------------------------
function savepatienttool_ClickedCallback(hObject, eventdata, handles)
save_patient_results(handles);

% --------------------------------------------------------------------
function savemenu_Callback(hObject, eventdata, handles)
save_patient_results(handles);


function save_patient_results(handles)
% Ask for the patient's name and file number and write the four running
% totals to "<file number>.xlsx", sheet "section I".
hastainput = inputdlg({'Name Surname','Folder Number'}, ...
                      'Customer', [1 50; 1 12]);
if isempty(hastainput) || isempty(strtrim(hastainput{2}))
    return;                                   % dialog cancelled
end
excelname = strtrim(hastainput{2});
[~,~,ext] = fileparts(excelname);
if isempty(ext)
    excelname = [excelname '.xlsx'];          % xlsAutoFitCol needs the extension
end
header = {'' , 'AD SOYAD','DOSYA NUMARASI','RBC','OXL','LPD','EPC'};
xlswrite(excelname,header,'section I');
xlswrite(excelname,hastainput','section I','B2');
xlswrite(excelname,str2double(get(handles.text6,'string')),'section I','D2');
xlswrite(excelname,str2double(get(handles.text7,'string')),'section I','E2');
xlswrite(excelname,str2double(get(handles.text8,'string')),'section I','F2');
xlswrite(excelname,str2double(get(handles.text9,'string')),'section I','G2');
if ispc
    xlsAutoFitCol(excelname,'section I','B:G');
end


% =====================================================================
%  Image folder
% =====================================================================

% --- Executes on button press in openimg.
function openimg_Callback(hObject, eventdata, handles)
open_image_folder(hObject, handles);

% --------------------------------------------------------------------
function opentool_ClickedCallback(hObject, eventdata, handles)
open_image_folder(hObject, handles);

% --------------------------------------------------------------------
function openmenu_Callback(hObject, eventdata, handles)
open_image_folder(hObject, handles);


function open_image_folder(hObject, handles)
% Load every *.bmp image of a folder and list the file names.
global fn
fn = uigetdir(handles.cdir,'Select directory');
if ~isequal(fn,0)
    handles.cdir = fn;
    img = dir(fullfile(handles.cdir,'*.bmp'));
    handles.I = cell(1,numel(img));
    for x = 1:numel(img)
        handles.I{x} = imread(fullfile(handles.cdir,img(x).name));
    end
    if ~isempty(img), set(handles.listbox1,'enable','on');
    else,             set(handles.listbox1,'enable','off');
    end
    set(handles.text5,'string',handles.cdir);
    set(handles.listbox1,'string',{img.name},'value',1);
end
guidata(hObject, handles);


% --- Executes on selection change in listbox1.
function listbox1_Callback(hObject, eventdata, handles)
global imgreal
index = get(handles.listbox1,'value');
axes(handles.axes1);
imshow(handles.I{index});
imgreal = handles.I{index};
guidata(hObject, handles);


% --- Executes during object creation, after setting all properties.
function listbox1_CreateFcn(hObject, eventdata, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% =====================================================================
%  Particle counting
% =====================================================================

% --- Executes on button press in countrbc.
function countrbc_Callback(hObject, eventdata, handles)
% Red blood cells: circles with a radius of 12-30 pixels.
global imgreal
if isempty(imgreal), return; end
[centers, radii] = imfindcircles(imgreal,[12 30],'Sensitivity',0.85,'Edge',0.05);
viscircles(centers, radii,'EdgeColor','b');
norbc = size(centers,1);
set(handles.text1,'string',norbc);
handles.totalrbc = handles.totalrbc + norbc;
set(handles.text6,'string',handles.totalrbc);
guidata(hObject, handles);


% --- Executes on button press in countoxl.
function countoxl_Callback(hObject, eventdata, handles)
% Calcium oxalate crystals: dark objects of 2500-3500 pixels after
% Otsu thresholding, hole filling and closing.
global imgreal
if isempty(imgreal), return; end
bw = im2bw(imgreal,graythresh(imgreal));
bw2 = imcomplement(bw);
openBW = bwareaopen(bw2,250);
bw4 = imfill(openBW,'holes');
closeBW = imclose(bw4,strel('disk',30));

BWfinal = keep_by_area(closeBW, 2500, 3500);
nookz = draw_objects(BWfinal, 'OKZ', 'r', 'r');
set(handles.text2,'string',nookz);
handles.totaloxl = handles.totaloxl + nookz;
set(handles.text7,'string',handles.totaloxl);
guidata(hObject, handles);


% --- Executes on button press in countepc.
function countepc_Callback(hObject, eventdata, handles)
% Epithelial cells: large dark objects of 3501-15000 pixels.
global imgreal
if isempty(imgreal), return; end
bw = im2bw(imgreal,graythresh(imgreal));
bw2 = imcomplement(bw);
dil = imdilate(bw2,strel('disk',3));
closeBW = imclose(dil,strel('disk',3));
bw4 = imfill(closeBW,'holes');
er = imerode(bw4,strel('disk',10));
opened = bwareaopen(er,2500);

BWfinal = keep_by_area(opened, 3501, 15000);
noepc = draw_objects(BWfinal, 'EPC', 'g', 'r');
set(handles.text4,'string',noepc);
handles.totalepc = handles.totalepc + noepc;
set(handles.text9,'string',handles.totalepc);
guidata(hObject, handles);


% --- Executes on button press in countlpd.
function countlpd_Callback(hObject, eventdata, handles)
% Lipid droplets: small bright objects of 50-1000 pixels.
global imgreal
if isempty(imgreal), return; end
bw = im2bw(imgreal,graythresh(imgreal));
dil = imdilate(bw,strel('disk',5));

BWfinal = keep_by_area(dil, 50, 1000);
nolip = draw_objects(BWfinal, 'LIP', 'y', '');
set(handles.text3,'string',nolip);
handles.totallpd = handles.totallpd + nolip;
set(handles.text8,'string',handles.totallpd);
guidata(hObject, handles);


function BWfinal = keep_by_area(BW, minCellSize, maxCellSize)
% Keep the connected components whose area is within [min, max] pixels.
yy = bwlabel(BW);
Stat = regionprops(yy,'Area');
Area = [Stat.Area];
for i = 1:numel(Area)
    if Area(i) < minCellSize || Area(i) > maxCellSize
        yy(yy==i) = 0;
    end
end
BWfinal = yy > 0;


function n = draw_objects(BWfinal, label, outerColor, innerColor)
% Outline and label the objects on the current axes; return their count.
hold on;
[B,~,~,A] = bwboundaries(BWfinal);
for k = 1:numel(B)
    boundary = B{k};
    text(boundary(1,2)-35,boundary(1,1)+13,label,'Color','r', ...
         'FontSize',10,'FontWeight','bold');
    if ~sum(A(k,:))
        plot(boundary(:,2), boundary(:,1), outerColor,'LineWidth',2);
        if ~isempty(innerColor)
            for l = find(A(:,k))'
                plot(B{l}(:,2), B{l}(:,1), innerColor,'LineWidth',2);
            end
        end
    end
end
n = numel(B);


% =====================================================================
%  Reset
% =====================================================================

% --- Executes on button press in reset.
function reset_Callback(hObject, eventdata, handles)
global imgreal vid fn
% Stop the camera preview first, if it is running.
if strcmp(get(handles.startcamera,'String'),'Stop')
    stoppreview(vid);
end
set(handles.startcamera,'String','Start');
axes(handles.axes1);
cla;
for t = [handles.text1 handles.text2 handles.text3 handles.text4 ...
         handles.text6 handles.text7 handles.text8 handles.text9]
    set(t,'string',0);
end
set(handles.text5,'string','');
handles.totalrbc = 0;
handles.totaloxl = 0;
handles.totalepc = 0;
handles.totallpd = 0;
imgreal = [];
fn = [];
set(handles.listbox1,'string','','value',1,'enable','off');
guidata(hObject, handles);


% =====================================================================
%  Camera
% =====================================================================

% --- Executes on button press in startcamera.
function startcamera_Callback(hObject, eventdata, handles)
global vid
if strcmp(get(handles.startcamera,'String'),'Start')
    set(handles.startcamera,'String','Stop');
    if isempty(vid) || ~isvalid(vid)
        vid = videoinput('winvideo', 1, 'MJPG_1280x720');
        vid.FramesPerTrigger = 1;
        vid.ReturnedColorspace = 'rgb';
        triggerconfig(vid, 'manual');
    end
    start_preview(vid, handles.axes1);
else
    set(handles.startcamera,'String','Start');
    stoppreview(vid);
end


% --- Executes on button press in capture.
function capture_Callback(hObject, eventdata, handles)
% Take a snapshot, save it as BMP and resume the live preview.
global vid imgreal
if ~strcmp(get(handles.startcamera,'String'),'Stop')
    return;
end
imgreal = getsnapshot(vid);
axes(handles.axes1);
imshow(imgreal);

[FileName, PathName] = uiputfile({'*.bmp','BMP Files'},'Save Image');
if ~isequal(FileName,0)
    imwrite(imgreal, fullfile(PathName,FileName), 'bmp');
end
start_preview(vid, handles.axes1);


function start_preview(vid, ax)
vidRes = get(vid, 'VideoResolution');
nBands = get(vid, 'NumberOfBands');
hImage = image(zeros(vidRes(2), vidRes(1), nBands), 'parent', ax);
preview(vid, hImage);


% =====================================================================
%  New patient folder
% =====================================================================

% --- Executes on button press in hastadosya.
function hastadosya_Callback(hObject, eventdata, handles)
new_patient_folder();

% --------------------------------------------------------------------
function newpatienttool_ClickedCallback(hObject, eventdata, handles)
new_patient_folder();

% --------------------------------------------------------------------
function newpatientmenu_Callback(hObject, eventdata, handles)
new_patient_folder();


function new_patient_folder()
foldername = inputdlg('New Patient Folder:');
if ~isempty(foldername) && ~isempty(strtrim(foldername{1}))
    mkdir(strtrim(foldername{1}));
end


% =====================================================================
%  Menu and clock
% =====================================================================

% --------------------------------------------------------------------
function menumenu_Callback(hObject, eventdata, handles)


% --------------------------------------------------------------------
function aboutmenu_Callback(hObject, eventdata, handles)
msgbox({'Yazılım NETAMED tarafından,' ...
        'T.C. Bilim, Sanayi ve Teknoloji Bakanlığı' ...
        'tarafından verilen Teknogirişim Sermaye Desteği ile yapılmıştır.' ...
        'Soru, görüş ve önerileriniz için:' ...
        'karakasmf@gmail.com'}, 'About','help');


% --- Executes during object creation, after setting all properties.
function text11_CreateFcn(hObject, eventdata, handles)
gui_clock(hObject);
