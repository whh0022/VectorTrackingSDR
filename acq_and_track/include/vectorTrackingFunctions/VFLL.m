function [track_results,tempPseudorangeRates,carrierFrequency] = VFLL(settings,track_results,ephem,X,A,receiveTime,transmitTime,svPos,svVel,clkBias,estPseudoranges)
%UNTITLED4 Summary of this function goes here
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
    estPseudoranges
end

arguments (Output)
    track_results
    tempPseudorangeRates
    carrierFrequency
end

ch = length(track_results);

%{
tempX = X;
tempX = A*tempX;
% tempReceiveTime = receiveTime + settings.T/2; % this is 1/2 of a time propagation?
% tempReceiveTime = receiveTime + settings.T; % this is 1/2 of a time propagation? 
tempReceiveTime = transmitTime + estPseudoranges/settings.c + 0.02;
tempSVPos = svPos;
tempSVVel = svVel;
tempClkBias = clkBias;
tempPseudoranges = zeros(ch,1);

for SV = 1:ch

    deltaPos = 1;
    % while (deltaPos > 0.001)

        tempPseudoranges(SV) = ((tempSVPos(SV,1) - tempX(1)).^2 + (tempSVPos(SV,2) - tempX(3)).^2 + (tempSVPos(SV,3) - tempX(5)).^2).^(1/2) + tempX(7) - track_results(SV).dopp_freq(track_results(SV).epoch_iter)*tempClkBias(SV);

        % [satPos,satVel,satClkCorr] = gpsL1satellitePos_smaller(ephem(SV),tempTransmitTime(SV),tempPseudoranges(SV));
        [posSV, velSV, clkBiasSV(:,1)] = gpsL1satellitePos(ephem(SV),0,tempPseudoranges(SV),tempReceiveTime(SV));

        deltaPos = norm(tempSVPos(SV,:) - posSV);
        tempSVPos(SV,:) = posSV;
        tempSVVel(SV,:) = velSV;
        tempClkBias(SV) = clkBiasSV;

    % end
end

los = sqrt((tempSVPos(:,1) - tempX(1)).^2 + (tempSVPos(:,2) - tempX(3)).^2 + (tempSVPos(:,3) - tempX(5)).^2);
ux = (tempSVPos(:,1) - tempX(1))./los;
uy = (tempSVPos(:,2) - tempX(3))./los;
uz = (tempSVPos(:,3) - tempX(5))./los;

tempPseudorangeRates = (tempSVVel(:,1) - tempX(2)).*ux + (tempSVVel(:,2) - tempX(4)).*uy + (tempSVVel(:,3) - tempX(6)).*uz + tempX(8);

carrierFrequency = settings.f_IF - tempPseudorangeRates/settings.wave_length;
%}


nextX = A*X;
nextReceiveTime = receiveTime + settings.T;

% [nextSVPos, nextSVel, ~] = gpsL1satellitePos(ephem,0,estPseudoranges,nextReceiveTime);
% los = sqrt((nextSVPos(:,1)-nextX(1)).^2 + (nextSVPos(:,2)-nextX(3)).^2 + (nextSVPos(:,3)-nextX(5)).^2);
% ux = (nextSVPos(:,1) - nextX(1))./los;
% uy = (nextSVPos(:,2) - nextX(3))./los;
% uz = (nextSVPos(:,3) - nextX(5))./los;
% tempPseudorangeRates = (nextSVel(:,1)-nextX(2)).*ux + (nextSVel(:,2)-nextX(4)).*uy + (nextSVel(:,3)-nextX(6)).*uz + nextX(8);

[nextSVPos, nextSVel, ~] = gpsL1satellitePos(ephem,0,estPseudoranges,nextReceiveTime);
los = sqrt((nextSVPos(:,1)-nextX(1)).^2 + (nextSVPos(:,2)-nextX(4)).^2 + (nextSVPos(:,3)-nextX(7)).^2);
ux = (nextSVPos(:,1) - nextX(1))./los;
uy = (nextSVPos(:,2) - nextX(4))./los;
uz = (nextSVPos(:,3) - nextX(7))./los;
tempPseudorangeRates = (nextSVel(:,1)-nextX(2)).*ux + (nextSVel(:,2)-nextX(5)).*uy + (nextSVel(:,3)-nextX(8)).*uz + nextX(11);


carrierFrequency = settings.f_IF - (tempPseudorangeRates/settings.wave_length);

end