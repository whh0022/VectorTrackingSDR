%% Check GPS Time
% Author: Tanner Watts, Auburn University GAVLAB

%--------------------------------------------------------------------------

% Description: This Matlab function provides a timecheck on GPS times
% incase a beginning of week or end of week crossover occurred while
% GPS time was being calculated. If a crossover did occur, this function
% provides the correction. Without this correction, the satellite positions
% calculated using the GPS time would be incorrect.

%--------------------------------------------------------------------------

% Input:

% time - The GPS time variable that needs to be checked and corrected if a
% beginning of week or end of week crossover occurred.

%--------------------------------------------------------------------------

% Output:

% corrTime - The GPS time variable after being checked and corrected if a
% crossover occurred.

%--------------------------------------------------------------------------

% Start of Check GPS Time Function

function corrTime = checkTimeGPS(time)

%--------------------------------------------------------------------------

% Check GPS Time Algorithm

halfWeek = 302400;  % seconds, half a week in GPS Time

corrTime = time;           % function output, if no correction is required 

if (time > halfWeek)                   % End of Week crossover
    corrTime = time - 2*halfWeek;      % subtract a full week to the time 
elseif (time < -halfWeek)              % Beginning of Week crossover
    corrTime = time + 2*halfWeek;      % add a full week to the time
end % if

%--------------------------------------------------------------------------

% End of Check GPS Time Function 

end % function corrTime = checkTime(time)

%--------------------------------------------------------------------------