function xlsAutoFitCol(filename,sheetname,varargin)
% XLSAUTOFITCOL  Set the given columns of an Excel sheet to auto-fit.
%
%   xlsAutoFitCol(filename,sheetname,range)
%   Example: xlsAutoFitCol('filename.xlsx','Sheet1','A:F')
%
%   Requires Windows with Microsoft Excel (ActiveX).
%
%   Third-party code: "Set columns in Excel to Auto Fit" by Tal Shir,
%   MATLAB Central File Exchange #23270,
%   https://www.mathworks.com/matlabcentral/fileexchange/23270
%   See THIRD_PARTY_NOTICES.md.

range = varargin{1};

[fpath,file,ext] = fileparts(char(filename));
if isempty(fpath)
    fpath = pwd;
end
Excel = actxserver('Excel.Application');
set(Excel,'Visible',0);
Workbook = invoke(Excel.Workbooks, 'open', [fpath filesep file ext]);

sheet = get(Excel.Worksheets, 'Item',sheetname);
invoke(sheet,'Activate');

ExAct = Excel.Activesheet;
ExActRange = get(ExAct,'Range',range);
ExActRange.Select;

invoke(Excel.Selection.Columns,'Autofit');

invoke(Workbook, 'Save');
invoke(Excel, 'Quit');
delete(Excel);
