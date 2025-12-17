%% Decode GPS Ephemeris
% Author: Tanner Watts, Auburn University GAVLAB

%--------------------------------------------------------------------------

% Description:

% This Matlab function decodes each acquired GPS satellite navigation
% message from the InPhase Prompt (IP) signal starting at the first
% preamble locations. The satellite Ephemeris, Ionospheric Correction
% Paramters, Coordinated Universal Time Parameters, Navigation Message
% Correction Table, and the GPS constellation Almanac are all decoded from
% the navigation message.

% In general, the IP signal is down-sampled and converted to binary symbols
% where each symbol represents a navigation message bit. Using the GPS
% Interface Control Document (IS-GPS-200H September 2013), the binary
% message is decoded into parameters the receiver uses to calculate its
% position, time, and velocity as well as acquire new GPS satellites.

%--------------------------------------------------------------------------

% Inputs:

% filteredResults - This is a structural variable that contains all the
% signal tracking information for each satellite signal channel that has a
% preamble.

% preambleLocations - This is an array variable where each value is the
% starting location of a subframe to its corresponding GPS satellite.
% The Matlab function needs to know where to begin decoding, GPS navigation
% messages cannot be decoded at any particular location, they require that
% decoding starts at a preamble to ensure a correct decoded message.

% settings - This is a struct variable that provides information about the
% signal tracking integration period, which is required to be known for
% this function.

%--------------------------------------------------------------------------

% Outputs:

% Ephemeris - This is a structural variable that contains all the
% ephemerides for each satellite signal channel. The ephemerides are
% decoded from each channel's navigation data message.

% filteredResults - The tracking results which were inputted into the
% function are modified to keep tracking results only for satellite signal
% channels that had a healthy ephemeris successfully decoded in this
% function.

% preambleLocations - The preamble locations which were inputted into the
% function are modified to keep preamble locations only for satellite
% signal channels that had a healthy ephemeris successfully decoded in this
% function.

% timeOfWeek - The GPS time in seconds since the beginning of the week for
% all the satellite signal channels' preamble locations.

%--------------------------------------------------------------------------

% Start of the Decode GPS Ephemeris Function

function [Ephemeris,filteredResults,preambleLocations,timeOfWeek,subframeID] = ...
    gpsL1decodeEphemeris_watts(trackingResults,preambleLocations,...
    D30StarInitial,T)

%--------------------------------------------------------------------------

% Initializing the Decode Ephemeris Function

rowLength = length(trackingResults);
columnLength = length(trackingResults(1).IP);
IP = zeros(rowLength,columnLength);

for i = 1:1:rowLength
    IP(i,:) = trackingResults(i).IP;
end % for i = 1:1:rowLength

sampleNumber = (20e-3)/T;
% Determines the number of IP samples for each navigation data bit

ephStatus = ones(rowLength,1);       % Status of each channel's ephemeris

gpsPi = 3.1415926535898;               % Pi defined by the GPS System

Kounter = 1;           % Counter variable used to save results in output


for SV = rowLength:-1:1
    
%--------------------------------------------------------------------------

    % Initializing Ephemeris Data
    
    % The Ephemeris data is sent to the receiver through 3 subframes and
    % is the most important data provided by the navigation message. The
    % Ephemeris is initialized as 'Not a Number' so the receiver knows
    % what ephemeris data has been brought in at the current time.
    
    % Subframe 1
    eph.weekNumber = NaN;
    eph.Accuracy = NaN;
    eph.health = NaN;
    eph.T_GD = NaN;
    eph.IODC = NaN;
    eph.t_oc = NaN;
    eph.a_f2 = NaN;
    eph.a_f1 = NaN;
    eph.a_f0 = NaN;
    
    % Subframe 2
    eph.IODE_sf2 = NaN;
    eph.C_rs = NaN;
    eph.deltan = NaN;
    eph.M_0 = NaN;
    eph.C_uc = NaN;
    eph.e = NaN;
    eph.C_us = NaN;
    eph.sqrtA = NaN;
    eph.t_oe = NaN;
    
    % Subframe 3
    eph.C_ic = NaN;
    eph.omega_0 = NaN;
    eph.C_is = NaN;
    eph.i_0 = NaN;
    eph.C_rc = NaN;
    eph.omega = NaN;
    eph.omegaDot = NaN;
    eph.IODE_sf3 = NaN;
    eph.iDot = NaN;
    
%--------------------------------------------------------------------------

    % Converting In-phase Prompt Correlators to Navigation Data Bits
    
    % The in-phase prompt correlators are converted to bit values [1 and 0
    % for positive and negative values] and are then down-sampled
    % accordingly to represent the GPS navigation data message within the
    % the current satellite signal channel.
    
    NavBitsSamp = IP(SV,preambleLocations(SV):columnLength) > 0;
    % Converts IP positive values to 1 and IP negaive values to 0 for the
    % current GPS satellite signal
    % Starts at the first preamble for the given satellite signal
    
    Counter = 1;   % Counter variable is required for Down-Sampling
    
    NavBits = zeros(1,floor(length(NavBitsSamp)/sampleNumber));
    
    for NAVBIT = 1:1:floor(length(NavBitsSamp)/sampleNumber)
        
        NavBits(NAVBIT) = round(mean(NavBitsSamp(Counter:Counter + ...
            sampleNumber - 1)));
        
        Counter = Counter + sampleNumber;
        % Counter is updated for next sample set
        
    end % for NAVBIT = 1:1:floor(columnLength/20)
     
%--------------------------------------------------------------------------

% Initialize GPS Navigation Message Decoding

%D30Star = IP(SV,preambleLocations(SV) - sampleNumber:...
    %preambleLocations(SV) - 1);
%D30Star = D30Star > 0;
%D30Star = round(mean(D30Star));
D30Star = dec2bin(D30StarInitial(SV));
% D30Star is initialized for the first subframe decoding since it is not
% within the NavBits array

for SUBFRAME = 0:1:floor(length(NavBits)/300) - 1
% This For-Loop reads every subframe for the current satellite signal
    
    WORDS = dec2bin(NavBits(1 + SUBFRAME*300:300 + SUBFRAME*300))';
    % The Navigation Message words for the current subframe
    
    for j = 1:10
        [WORDS(30*(j-1)+1 : 30*j)] = checkPolarity(WORDS(30*(j-1)+1 : 30*j), D30Star);
        D30Star = WORDS(30*j);
    end
    % Checking Polarity of each word in subframe with checkPolarity
    % function
    % checkPolarity function corrects polarity if needed
    
%--------------------------------------------------------------------------

    % Reading the Time of Week (TOW)

    % Every subframe, no matter what subframe it is, provides the TOW.
    % The TOW provided in the Navigation Message is the TOW for the 
    % next subframe, which means that the TOW needs to be corrected.
    
    if (SUBFRAME == 0)

        TOW(SV) = bin2dec(WORDS(31:47))*6 - 6;                % seconds
        
    end % if (SUBFRAME == 0)
    
%--------------------------------------------------------------------------

    % Determine the Subframe

    % The subframe ID needs to be read to determine what subframe is being
    % decoded.

    subframeID = bin2dec(WORDS(50:52));
    % Bits 50 - 52 in a subframe represent the subframe ID
    
% An If-Statement is used to decode the correct subframe depending on the
% subframe ID read.
    % subframeID = 1    >>>>>>  Subframe 1
    % subframeID = 2    >>>>>>  Subframe 2
    % subframeID = 3    >>>>>>  Subframe 3
    % subframeID = 4    >>>>>>  Subframe 4
    % subframeID = 5    >>>>>>  Subframe 5
    
%--------------------------------------------------------------------------

                  % Decoding for Subframe 1
                  
    if (subframeID == 1)
            
            % Subframe 1 contains the GPS Week Number, the URA Index
            % (Accuracy), the Satellite Health, the Satellite Clock
            % Corrections for the current GPS SV signal.
            
            eph.weekNumber = bin2dec(WORDS(61:70)) + 1024;
            eph.Accuracy = bin2dec(WORDS(73:76));
            eph.health = bin2dec(WORDS(77:82));
            eph.T_GD = twosComp2dec(WORDS(197:204))*(2^(-31));
            eph.IODC = bin2dec([WORDS(83:84) WORDS(197:204)]);
            eph.t_oc = bin2dec(WORDS(219:234))*(2^4);
            eph.a_f2 = twosComp2dec(WORDS(241:248))*(2^(-55));
            eph.a_f1 = twosComp2dec(WORDS(249:264))*(2^(-43));
            eph.a_f0 = twosComp2dec(WORDS(271:292))*(2^(-31));
            
            % weekNumber = GPS Week Number (weeks since Jan 6, 1980)
            % Accuracy = URA Index (User Range Accuracy)
            % health = Satellite Navigation Data Health Status
            % T_GD = Satellite Group Delay Differential (s)
            % IODC = Issue of Data, Clock
            % t_oc = Clock Correction Reference Time (s)
            % a_f2 = Satellite Clock Correction (s/s^2)
            % a_f1 = Satellite Clock Correction (s/s)
            % a_f0 = Satellite Clock Correction (s)
            
%--------------------------------------------------------------------------

          % Decoding for Subframe 2
          
    elseif (subframeID == 2)
            
            % Subframe 1 contains Part 1 of the Ephemeris for the current
            % GPS satellite signal
            
            eph.IODE_sf2 = bin2dec(WORDS(61:68));
            eph.C_rs = twosComp2dec(WORDS(69: 84))*(2^(-5));
            eph.deltan = twosComp2dec(WORDS(91:106))*(2^(-43))*gpsPi;
            eph.M_0 = twosComp2dec([WORDS(107:114) WORDS(121:144)])...
                *(2^(-31))*gpsPi;
            eph.C_uc = twosComp2dec(WORDS(151:166))*(2^(-29));
            eph.e = bin2dec([WORDS(167:174) WORDS(181:204)])*(2^(-33));
            eph.C_us = twosComp2dec(WORDS(211:226))*(2^(-29));
            eph.sqrtA = bin2dec([WORDS(227:234) WORDS(241:264)])*(2^(-19));
            eph.t_oe = bin2dec(WORDS(271:286))*(2^4);
            
            % IODE_sf2 = Issue of Data, Ephemeris for Subframe 2
            % C_rs = Orbit Radius Correction - Sine Harmonic (m)
            % deltan = Mean Motion (semicircles/s)
            % M_0 = Mean Anomaly (semicircles)
            % C_uc = Argument of Latitude Correction - Cosine Harmonic
            %        (radians)
            % e = Eccentricity (unitless)
            % C_us = Argument of Latitude Correction - Sine Harmonic
            %        (radians)
            % sqrtA = Square Root of Semi-Major Axis (m^(1/2))
            % t_oe = Ephemeris Reference Time (s)
            
%--------------------------------------------------------------------------

          % Decoding for Subframe 3
          
    elseif (subframeID == 3)
            
            % Subframe 3 contains Part 2 of the Ephemeris for the current
            % GPS satellite signal
            
            eph.C_ic = twosComp2dec(WORDS(61:76))*(2^(-29));
            eph.omega_0 = twosComp2dec([WORDS(77:84) WORDS(91:114)])...
                *(2^(-31))*gpsPi;
            eph.C_is = twosComp2dec(WORDS(121:136))*(2^(-29));
            eph.i_0 = twosComp2dec([WORDS(137:144) WORDS(151:174)])...
                *(2^(-31))*gpsPi;
            eph.C_rc = twosComp2dec(WORDS(181:196))*(2^(-5));
            eph.omega = twosComp2dec([WORDS(197:204) WORDS(211:234)])...
                *(2^(-31))*gpsPi;
            eph.omegaDot = twosComp2dec(WORDS(241:264))*(2^(-43))*gpsPi;
            eph.IODE_sf3 = bin2dec(WORDS(271:278));
            eph.iDot = twosComp2dec(WORDS(279:292))*(2^(-43))*gpsPi;
            
            % C_ic = Inclination Correction - Cosine Harmonic (radians)
            % omega_0 = Longitude of Ascending Node (semicircles)
            % C_is = Inclination Correction - Sine Harmonic (radians)
            % i_0 = Inclination Angle (semicircles)
            % C_rc = Orbit Radius Correction - Cosine Harmonic (m)
            % omega = Argument of Perigee (semicircle)
            % omegaDot = Right Ascension Rate (semicircles/s)
            % IODE_sf3 = Issue of Data, Ephemeris for Subframe 3
            % iDot = Inclination Rate (semicircles/s) 
            
%--------------------------------------------------------------------------

    % Decoding Subframes 4 and 5
    
    % Subframes 4 and 5 contain almanac and additional clock information
    % that will not be decoded in this function.
    
    end % if (subframeID == 1)
    
%--------------------------------------------------------------------------

    % Checking the Current Ephemeris
    
    % After 5 subframes have decoded for a satellite signal channel, a
    % series of checks are performed to ensure the transmitted ephemeris is
    % healthy to be used by the receiver. If the ephemeris passes the
    % checks, then decoding begins for the next satellite signal channel.
    % If the ephemeris does not pass the checks, then decoding will
    % continue for the current satellite signal channel in hope that a
    % healthy ephemeris will be able to be decoded.
    
    if (SUBFRAME >= 4)
        
        %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        % CHECK 1: FULL EPHEMERIS HAS BEEN DECODED
        % If the full ephemeris has not been decoded after 5 subframes,
        % decoding needs to be continued.
        if ((isnan(eph.weekNumber) == 1) || (isnan(eph.a_f0) == 1) || ...
                (isnan(eph.IODE_sf2) == 1) || ...
                (isnan(eph.t_oe) == 1) || (isnan(eph.C_ic) == 1) || ...
                (isnan(eph.iDot) == 1))
            
            ephStatus(SV) = 0;     % Ephemeris status labeled "bad"
            continue % Decoding starts for the next subframe
            
        end % if ((isnan(eph.weekNumber) == 1) || (isnan(eph.a_f0) == 1)...
        %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        
        %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        % CHECK 2: SATELLITE SIGNAL HEALTH
        % If the satellite health status is not zero, that means the
        % ephemeris is communicating bad information to the receiver.
        % The ephemeris measurement is thrown out if the health status
        % is not zero, and decoding continues for the current channel.
        if (eph.health ~= 0)
            
            ephStatus(SV) = 0;     % Ephemeris status labeled "bad"
            continue % Decoding starts for the next subframe
            
        end % if(eph.health ~= 0)
        %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        
        %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        % CHECK 3: ISSUE OF DATA, EPHEMERIS, SUBFRAMES 2 AND 3
        % The IODE for subframes 2 and 3 need to have the same value to
        % ensure the ephemerides correspond with one-another. If the
        % IODE's are not equivalent, the ephemeris measurement is thrown
        % out, and decoding continues for the current channel.
        if (eph.IODE_sf2 ~= eph.IODE_sf3)
            
            ephStatus(SV) = 0;     % Ephemeris status labeled "bad"
            continue % Decoding starts for the next subframe
            
        end % if (IODE_sf2 ~= IODE_sf3)
        %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        
        %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        % CHECK 4: ECCENTRICITY
        % The eccentricity of GPS orbits are 0.02 or smaller. This check
        % removes the current ephemeris measurement if the eccentricity 
        % is greater than or equal to 0.025 or if the eccentricity is
        % negative.
        if ((eph.e >= 0.025) || (eph.e < 0))
            
            ephStatus(SV) = 0;     % Ephemeris status labeled "bad"
            continue % Decoding starts for the next subframe
            
        end % if ((eph.e >= 0.025) || (eph.e < 0))
        %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        
        %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        % CHECK 5: SEMI-MAJOR AXIS
        % GPS orbits have semi-Major axises (A) near 26,560 km. The sqrtA
        % should be near 5136 m^(1/2). This check looks to see that the 
        % sqrtA is between 5000 and 5200. If sqrtA is not in this range,
        % the ephemeris measurement is thrown out.
        if ((eph.sqrtA < 5000) || (eph.sqrtA > 5200))
            
            ephStatus(SV) = 0;     % Ephemeris status labeled "bad"
            continue % Decoding starts for the next subframe
            
        end % ((eph.sqrtA > 5000) && (eph.sqrtA < 5200))
        %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        
        %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        % CHECK 6: INCLINATION ANGLE
        % GPS orbits have inclination angles near 55 degrees (0.96 radians)
        % This checks looks to see that the inclination angle is between
        % 0.90 radians and 1.00 radians. If this check isn't met, the 
        % ephemeris measurement is thrown out.
        if ((eph.i_0 < 0.90) || (eph.i_0 > 1.00))
            
            ephStatus(SV) = 0;     % Ephemeris status labeled "bad"
            continue % Decoding starts for the next subframe
            
        end % if ((eph.i_0 < 0.90) || (eph.i_0 > 1.00))
        %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        
        % When the ephemeris passes all the checks, the ephemeris is
        % labeled as "good".
        ephStatus(SV) = 1;
        eph.PRN = trackingResults(SV).PRN;
        
        break  % Decoding starts for the next satellite signal channel
           
    end % if (SUBFRAME >= 4)
    
end % for SUBFRAME = 0:1:floor(length(NavBits)/300) - 1

%--------------------------------------------------------------------------

% Outputting the Ephemeris

% If the decoded ephemeris for the current satellite signal channel is
% healhty, then it is added to the function output, Ephemeris. If the
% decoded ephemeris is not healthy, then the ephemeris is not added to the
% function output and the filteredResults (tracking results) for the
% current channel are removed.

if (ephStatus(SV) == 1)
    
    Ephemeris(Kounter) = eph;
    filteredResults(Kounter) = trackingResults(SV);
    Kounter = Kounter + 1;
    % Ephemeris for current channel is added to function output
    
else % if (ephStatus(SV) == 1)
    
    % Filtered Results are removed if channel's ephemeris is not healthy
    TOW(SV) = [];        % TOW is removed for the current satellite channel
    
    preambleLocations(SV) = [];   % Preamble Location removed
    
end % if (ephStatus(SV) == 1)

end % for SV = rowLength:-1:1

%--------------------------------------------------------------------------

% Flipping the Ephemeris

% The function output needs to be flipped to keep the ephemeris aligned
% appropriatly with the filteredResults (the tracking results)

if (rowLength > 1)

Ephemeris(1:1:(Kounter - 1)) = Ephemeris((Kounter - 1):-1:1);
filteredResults(1:1:(Kounter - 1)) = filteredResults((Kounter - 1):-1:1);

else


end % if (rowLength > 1)

%--------------------------------------------------------------------------

% Checking the Time of Week (TOW) for Each Channel

timeOfWeek = TOW(1);           % Average of all TOW measurements

for Channel = 1:1:length(TOW)
    
    if (TOW(Channel) ~= timeOfWeek)
        
        disp('TOWs do not match up in decoding of navigation messages.');
        
    end % if (TOW(Channel) ~= timeOfWeek)
      
end % for Channel = 1:1:length(TOW)

%--------------------------------------------------------------------------

% End of Decode GPS Ephemeris Function

end % function Ephemeris = decodeEphemeris(filteredResults,settings)

%--------------------------------------------------------------------------