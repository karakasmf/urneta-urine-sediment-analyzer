function s = gui_clock(hObject)
% GUI_CLOCK  Show the current date and time in a uicontrol, updated every second.
%   The timer is stopped and deleted when the control is deleted.
set(hObject, 'string', datestr(now), ...
             'fontsize', 12, ...
             'fontweight', 'bold');
s = hObject;
t = timer('ExecutionMode', 'fixedRate', ...
          'Period', 1, ...
          'Tag', 'ClockTag', ...
          'TimerFcn', @UpdateClock);
start(t);
set(hObject, 'DeleteFcn', @CloseClock);

    function UpdateClock(varargin)
        if ishandle(s)
            set(s, 'String', datestr(now));
        end
    end

    function CloseClock(varargin)
        stop(t);
        delete(t);
    end
end
