function [track_results,codeFrequency,carrierFrequency] = VDFLL(settings,track_results,ephem,X,A,receiveTime,tau,rawPseudoranges,estPseudoranges,correctedPseudoranges)
%UNTITLED8 Summary of this function goes here
%   Detailed explanation goes here
arguments (Input)
    settings
    track_results
    ephem
    X
    A
    receiveTime
    tau
    rawPseudoranges
    estPseudoranges
    correctedPseudoranges
end

arguments (Output)
    track_results
    codeFrequency
    carrierFrequency
end


%{
T = 20e-3;
ch = length(track_results);

tempX = A*X;
% tempTransmitTime = transmitTime + T; % this is an attempt at a time propagation
tempReceiveTime = receiveTime + T;
% tempReceiveTime = receiveTime + estPseudoranges./settings.c;
% tempPseudoranges = zeros(ch,1);
% tempPseudorangeRates = zeros(ch,1);


% lambda_code = (1/settings.Lc) * settings.c;
% lambda_carrier = settings.c / settings.f_L1;

% for SV = 1:ch
%     PRN_list(SV) = vector_results(SV).SV;
% end

PRN_list = 1:ch;


% new attempt

[tempsPos, tempsVel, tempsClk] = satpos(tempReceiveTime,PRN_list,nav_results.ephem);
% [tempsPos, tempsVel, tempsClk] = satpos(tempReceiveTime,PRN_list,nav_results.ephem);

tempLos = sqrt((tempX(1)-tempsPos(1,:)').^2 + (tempX(3)-tempsPos(2,:)').^2 + (tempX(5)-tempsPos(3,:)').^2);
ux = (tempX(1) - tempsPos(1,:)')./tempLos;
uy = (tempX(3) - tempsPos(2,:)')./tempLos;
uz = (tempX(5) - tempsPos(3,:)')./tempLos;

% temporary Pseudorange
tempPseudoranges = tempLos + tempX(7) - settings.c*tempsClk';

% temp p rate
tempPseudorangeRates = (tempX(2) - tempsVel(1,:)').*ux + (tempX(4) - tempsVel(2,:)').*uy + (tempX(6) - tempsVel(3,:)').*uz + tempX(8);

% Fcode = settings.fc - (tempPseudoRange' - estPseudoranges)/(lambda_code * T); 
% 
% Fcarrier = -tempPseudoRangeRate' / lambda_carrier;



% for SV = 1:ch
% 
%     [tempSVPos,tempSVVel,tempClkBias,~] = gpsL1satellitePos(nav_results.ephem(SV),nav_results.lastTOW,tempPseudoranges(SV),tempReceiveTime);
%     [tempsPos, tempsVel, tempsClk] = satpos(tempReceiveTime,vector_results(SV).SV,nav_results.ephem(SV));
% 
%     % line of sight vector
%     los = sqrt(tempSVPos(1)-tempX(1).^2 + (tempSVPos(2)-tempX(3)).^2 + (tempSVPos(3)-tempX(5)).^2);
%     ux = (tempX(1) - tempSVPos(1))/los;
%     uy = (tempX(3) - tempSVPos(2))/los;
%     uz = (tempX(5) - tempSVPos(3))/los;
% 
%     tempPseudoranges(SV) = ((tempSVPos(1) - tempX(1)).^2 + (tempSVPos(2) - tempX(3)).^2 + (tempSVPos(3) - tempX(5)).^2).^(1/2) + tempX(7) - settings.c*tempClkBias;
%     tempPseudorangeRates(SV) = -ux.*(tempSVVel(1)-tempX(2)) - uy.*(tempSVVel(2)-tempX(4)) - uz.*(tempSVVel(3)-tempX(6)) + tempX(8);
% 
% end

Fcode = settings.fc - (tempPseudoranges - estPseudoranges)/(settings.chip_width * T);
Fcarrier = -tempPseudorangeRates / settings.wave_length;
 
% codeError = (tempPseudoranges - estPseudoranges + tempClkBias'*settings.c)/settings.chip_width;
% codeFrequency = settings.fc - codeError/0.001;

% these two are from Daniel's Thesis
% Fcode = (settings.fc*T - tau) ./ (tempReceiveTime-receiveTime);
% Fcarrier = settings.f_IF - (tempPseudoRangeRate')/settings.wave_length;
%}



% propagate state
nextX = A*X;
nextReceiveTime = receiveTime + settings.T;

if settings.dynamic_model == "constant_velocity"

    % calculate SV variables at next epoch
    [nextSVPos, nextSVel, ~] = gpsL1satellitePos(ephem,0,estPseudoranges,nextReceiveTime);
    los = sqrt((nextSVPos(:,1)-nextX(1)).^2 + (nextSVPos(:,2)-nextX(3)).^2 + (nextSVPos(:,3)-nextX(5)).^2);
    ux = (nextSVPos(:,1) - nextX(1))./los;
    uy = (nextSVPos(:,2) - nextX(3))./los;
    uz = (nextSVPos(:,3) - nextX(5))./los;
    % VFLL - pseudorange rates and carrier frequency
    nextEstPseudorangeRates = (nextSVel(:,1)-nextX(2)).*ux + (nextSVel(:,2)-nextX(4)).*uy + (nextSVel(:,3)-nextX(6)).*uz + nextX(8);
    carrierFrequency = settings.f_IF - (nextEstPseudorangeRates/settings.wave_length);

    % VDLL - pseudoranges and code frequency
    [nextSVPos, ~, nextClkBias] = gpsL1satellitePos(ephem,0,rawPseudoranges,nextReceiveTime);
    nextEstPseudoranges = sqrt(((nextSVPos(:,1)-nextX(1)).^2 + (nextSVPos(:,2)-nextX(3)).^2 + (nextSVPos(:,3)-nextX(5)).^2)) + nextX(7) - settings.c*nextClkBias';
    codeFrequency = settings.fc - ((nextEstPseudoranges-estPseudoranges)/(settings.chip_width*settings.T));
    % codeFrequency = settings.fc * (1-(nextEstPseudoranges-estPseudoranges)/(settings.c*settings.T));


elseif settings.dynamic_model == "constant_acceleration"


    % calculate SV variables at next epoch
    [nextSVPos, nextSVel, nextClkBias] = gpsL1satellitePos(ephem,0,estPseudoranges,nextReceiveTime);
    los = sqrt((nextSVPos(:,1)-nextX(1)).^2 + (nextSVPos(:,2)-nextX(4)).^2 + (nextSVPos(:,3)-nextX(7)).^2);
    ux = (nextSVPos(:,1) - nextX(1))./los;
    uy = (nextSVPos(:,2) - nextX(4))./los;
    uz = (nextSVPos(:,3) - nextX(7))./los;

    % VFLL - pseudorange rates and carrier frequency
    nextEstPseudorangeRates = (nextSVel(:,1)-nextX(2)).*ux + (nextSVel(:,2)-nextX(5)).*uy + (nextSVel(:,3)-nextX(8)).*uz + nextX(11);
    carrierFrequency = settings.f_IF - (nextEstPseudorangeRates/settings.wave_length);

    % VDLL - pseudoranges and code frequency
    % [nextSVPos, ~, nextClkBias] = gpsL1satellitePos(ephem,0,rawPseudoranges,nextReceiveTime);
    nextEstPseudoranges = sqrt(((nextSVPos(:,1)-nextX(1)).^2 + (nextSVPos(:,2)-nextX(4)).^2 + (nextSVPos(:,3)-nextX(7)).^2)) + nextX(10) - settings.c*nextClkBias';
    codeFrequency = settings.fc - ((nextEstPseudoranges-estPseudoranges)/(settings.chip_width*settings.T));
    % codeFrequency = settings.fc * (1-(nextEstPseudoranges-estPseudoranges)/(settings.c*settings.T));


end







% these two are from Daniel's Thesis
% carrierFrequency = (settings.f_IF - (nextEstPseudorangeRates')/settings.wave_length);
% codeFrequency = (settings.fc*settings.T - tau) ./ (nextReceiveTime-receiveTime);

end