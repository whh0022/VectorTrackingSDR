function [track_results,codeError,codeFrequency] = VDLL(settings,track_results,ephem,X,A,receiveTime,transmitTime,svPos,svVel,clkBias,rawPseudoranges,estPseudoranges)
%UNTITLED3 Summary of this function goes here
%   Detailed explanation goes here
arguments (Input)
    settings
    track_results
    ephem
    X
    A
    receiveTime
    transmitTime
    svPos
    svVel
    clkBias
    rawPseudoranges
    estPseudoranges
end

arguments (Output)
    track_results
    codeError
    codeFrequency
end

ch = length(track_results);

%{
tempX = A*X;
% tempX = X;
% tempReceiveTime = receiveTime + settings.T; % this is an attemp at a time propagation
tempReceiveTime = transmitTime + estPseudoranges/settings.c + 0.02;
tempSVPos = svPos;
tempSVVel = svVel;
tempClkBias = clkBias;
tempPseudoranges = zeros(ch,1);

for SV = 1:ch
    % deltaPos = 1;
    % while (deltaPos > 0.001)

        tempPseudoranges(SV) = ((tempSVPos(SV,1) - tempX(1)).^2 + (tempSVPos(SV,2) - tempX(3)).^2 + (tempSVPos(SV,3) - tempX(5)).^2).^(1/2) + tempX(7) - settings.c*tempClkBias(SV);

        [satPos,satVel,satClkCorr] = gpsL1satellitePos(ephem(SV),0,tempPseudoranges(SV),tempReceiveTime(SV));
        % [posSV, velSV, clkBiasSV(:,1)] = gpsL1satellitePos(ephem(SV),0,tempPseudoranges(SV),tempReceiveTime);

        deltaPos = norm(tempSVPos(SV,:) - satPos);
        tempSVPos(SV,:) = satPos;
        tempSVVel(SV,:) = satVel;
        tempClkBias(SV) = satClkCorr;

    % end
end

% codeError = (tempPseudoranges - rawPseudoranges + clkBias*settings.c)/settings.chip_width;
% codeError = (tempPseudoranges - correctedPseudoranges)/settings.chip_width;
% for SV = 1:ch
%     codeError(SV) = track_results(SV).rem_code_phase(track_results(SV).epoch_iter);
% end
% codeFrequency = settings.fc - codeError/settings.T;
codeFrequency = (settings.fc *settings.T-codeError') ./ (tempReceiveTime-receiveTime);
%}


codeError = 0;


nextX = A*X;
nextReceiveTime = receiveTime + settings.T;

% nextClkBias = NaN(ch,1);

[nextSVPos, ~, nextClkBias] = gpsL1satellitePos(ephem,0,rawPseudoranges,nextReceiveTime);


% nextEstPseudoranges = sqrt(((nextSVPos(:,1)-nextX(1)).^2 + (nextSVPos(:,2)-nextX(3)).^2 + (nextSVPos(:,3)-nextX(5)).^2)) + nextX(7) - settings.c*nextClkBias';

nextEstPseudoranges = sqrt(((nextSVPos(:,1)-nextX(1)).^2 + (nextSVPos(:,2)-nextX(4)).^2 + (nextSVPos(:,3)-nextX(7)).^2)) + nextX(10) - settings.c*nextClkBias';

codeFrequency = settings.fc - ((nextEstPseudoranges-estPseudoranges)/(settings.chip_width*settings.T));

end