%% GPS L1 Find Preambles
% Author: Tanner Watts, Auburn University GAVLAB

%--------------------------------------------------------------------------

% Description: This Matlab Function finds the first preamble for every
% acquired GPS satellite's navigation message. The navigation bits in each
% satellite navigation message are correlated to a replica preamble to 
% determine the start location of a preamble. When the correlation is
% successful, the preamble must pass two tests:

% Test 1: The preamble must pass the ParityCheck, which is done using the
% ParityCheck Matlab Function.

% Test 2: The next acquired preamble after the initial preamble must occur
% exactly 6 seconds after the intial preamble.

% When both tests are passed the preamble is stored and the function begins
% looking for the preamble for the next GPS satellite signal.

%--------------------------------------------------------------------------

% Start of GPS L1 Find Preambles Function

function [preambleLocations,D30Star,filteredResults] = gpsL1findPreambles(trackingResults,T)

%--------------------------------------------------------------------------

% Inputs:

% trackingResults - This is a structural variable that contains the 
% tracking information. This function will find satellite signals with 
% a preamble and then use the trackingResults to modify variables to only
% contain information for satellite signals with a located preamble.

% settings - This is a struct variable that provides information about the
% signal tracking integration period, which is required to be known for
% this function.

%--------------------------------------------------------------------------

% Outputs:

% preambleLocations - This is an array value that outputs the first
% preamble found for every GPS satellite signal. These preambles can then
% be used to begin decoding the navigation message.

% Filtered_Results - This is a structural array that contains the tracking 
% results for satellite signals that had a preamble located in this Matlab
% function. Signals that did not have a preamble located do not have their
% tracking results in this variable. The Filtered_Results variable contains
% the following variables.

%--------------------------------------------------------------------------

% Time Threshold

% The number of samples between two GPS preambles is intialized from the
% signal tracking integration period. GPS preambles occur 6 seconds apart.

timeThreshold = 6/T;

%--------------------------------------------------------------------------

% Generating and Sampling the GPS Preamble

% To correlate the navigation data extracted from signal tracking to a
% replica GPS preamble, the replica preamble must be sampled accordingly.
% The number of samples for the replica preamble is determined by the
% integration period that was used for signal tracking to develop the
% Inphase correlators.

preamble = [1,-1,-1,-1,1,-1,1,1];       % GPS Navigation Message Preamble

samplesPerBit = (20e-3)/T;
% The number of samples required for each navigation data bit

samplingPeriod = ceil(1/samplesPerBit:1/samplesPerBit:8);
% Sampling Period for the Preamble

totalSamples = 8*samplesPerBit;
% Total number of samples required for the replica GPS preamble

sampledPreamble = zeros(1,totalSamples);
dataPreamble = zeros(1,8);

for Sample = 1:1:totalSamples
    
    sampledPreamble(Sample) = preamble(samplingPeriod(Sample));
    % Sampled GPS Preamble

end % for Sample = 1:1:samplesPerBit*8

%--------------------------------------------------------------------------

% Converting the In-Phase Prompt Correlator to Bit Values (-1 and 1)

% The navigation data bits are represented within the Inphase Prompt (IP)
% correlators from signal tracking. For IP values greater than 0, the
% navigation data bit sample is represented as a 1. For IP values less than
% or equal to 0, the navigation data bit sample is represented as a -1.

rowLength = length(trackingResults);
columnLength = length(trackingResults(1).IP);
IP = zeros(rowLength,columnLength);

for i = 1:1:rowLength
    IP(i,:) = trackingResults(i).IP;
end % for i = 1:1:rowLength

NavBits = zeros(rowLength,columnLength);   % NavBits variable initialized

for Channel = 1:1:rowLength
    
    for Bit = 1:1:columnLength
        
        if (IP(Channel,Bit) > 0)
            NavBits(Channel,Bit) = 1;
        elseif (IP(Channel,Bit) <= 0)
            NavBits(Channel,Bit) = -1;
        end % if (IP(Channel,Bit) > 0)
        
    end % for Bit = 1:1:columnLength
     
end % for Channel = 1:1:rowLength

%--------------------------------------------------------------------------

% Finding the 1st Preambles for each Satellite Signal

% The replica preamble is correlated continously correlated with the
% navigation data until a preamble is found. The code then goes through a
% series of tests to determine whether a true preamble was or was not
% found.

SVcounter = 1;         % This counter variable is used to save located
                       % preambles
                       
ParityBits = zeros(1,32);
                       
%##########################################################################
for SV = 1:1:rowLength   % First For-Loop corresponds to each Satellite
    
    Loc = [];          % Location Array starts empty for each Satellite
    Counter = 0;       % Counter variable needed to save Preamble Locations
    
    %@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
    for BIT = 1:1:(columnLength - totalSamples)
    % Second For-Loop searches NavBits
    
        sampledData = NavBits(SV,BIT:BIT + totalSamples - 1);
        
        knt = 1;
        for k = 1:1:8
            dataPreamble(k) = mean(sampledData(knt:knt+...
                samplesPerBit- 1));
            if (dataPreamble(k) > 0)
                dataPreamble(k) = 1;
            elseif (dataPreamble(k) < 0)
                dataPreamble(k) = -1;
            end % if (dataPreamble(k) > 0)
            knt = knt + samplesPerBit;
        end % for k = 1:1:8
        
        %preamCorrelation = sum(abs(sampledPreamble...
            %+ NavBits(SV,BIT:BIT + totalSamples - 1))); 
        preamCorrelation = sum(abs(preamble + dataPreamble));
        % Correlation between Navigation Bits and Sampled Preamble
        
        %$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$
        if (((preamCorrelation == (16)) || ...
                (preamCorrelation == 0)) && (BIT > 2*16))
            
            ParityBitsSamp = NavBits(SV,BIT - samplesPerBit*2:...
                BIT + 30*samplesPerBit - 1);
            
            % If the preamble correlation is 320 for regular bits and 0
            % for inverted bits, this starts the process of finding 
            % each SV signal's preamble
            
            Xounter = 1; % This counter varialbe is required for down-
                         % sampling
            
            %&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&
            for NAVBIT = 1:1:32  % Third For-Loop for Down-sampling
                
               ParityBits(NAVBIT) = mean(ParityBitsSamp(Xounter:...
                   Xounter + samplesPerBit - 1));
               Xounter = Xounter + samplesPerBit;
               
               % The navigation bits are down-sampled to navigation bits. 
               % This is required for the ParityCheck Matlab Function.
                
            end % for NAVBIT = 1:1:32  % Third For-Loop for Down-sampling
            %&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&
            
            ParityStatus = ParityCheck(ParityBits);
            % Checks Parity with ParityCheck Matlab Function
            
            % ParityStatus = 1 (regular) or -1 (inverted) if the preamble
            % passes the ParityCheck
            
            % ParityStatus = 0 if the preamble does not pass the
            % ParityCheck
            
            %**************************************************************
            if (ParityStatus ~= 0)      % If-Statement for Parity Checking
                Counter = Counter + 1;
                Loc(Counter) = BIT;
                
                % If the ParityStatus is not zero, the start of the
                % preamble is added to the Location Array
                
            end % Second If-Statement (Parity Check)
            %**************************************************************
            
            %!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
            if ((Counter >= 2) && (Loc(Counter) - Loc(Counter - 1)...
                    == timeThreshold))
                preamLocations(SVcounter,1) = Loc(Counter - 1);
                SVchannel(SVcounter) = SV;
                SVcounter = SVcounter + 1;
                break
            elseif ((Counter >= 3) && (Loc(Counter) - Loc(Counter - 2)...
                    == timeThreshold))
                preamLocations(SVcounter,1) = Loc(Counter - 2);
                SVchannel(SVcounter) = SV;
                SVcounter = SVcounter + 1;
                break
            elseif ((Counter >= 4) && (Loc(Counter) - Loc(Counter - 3)...
                    == timeThreshold))
                preamLocations(SVcounter,1) = Loc(Counter - 3);
                SVchannel(SVcounter) = SV;
                SVcounter = SVcounter + 1;
                break
                
                % Every added preamble for each satellite is compared up to
                % the 3 previous preambles for the satellite signal. When
                % a preamble is found, the For-Loop is broke and a preamble
                % search starts for the next satellite signal.
                
            end % Third If-Statement (Saves First Preamble for each SV)
            %!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

        end % First If-Statement (Preamble Correlation)
        %$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$
        
    end % for BIT = 1:1:(columnLength - samplesPerBit)
    %@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
    
end % SV = 1:1:rowLength   % First For-Loop corresponds to each Satellite
%##########################################################################

%--------------------------------------------------------------------------

% Outputting the Information

% The preambles from each satellite signal channel are checked with one
% another to ensure they are all at the same point in the navigation data
% that is synchrously transmitted by all GPS satellite signals. The
% satellite signal channels that do have an accurate preamble then have
% their signal tracking information placed into the function output
% filteredResults.

if exist('preamLocations','var') == 1
    minimum = min(preamLocations);              % The earliest preamble
    Knt = 1;
    
    for sat = 1:1:length(SVchannel)
        
      threshold = preamLocations(sat) - minimum;
        
      if (threshold < 1000)
      
      preambleLocations(Knt) = preamLocations(sat);
      
      filteredResults(Knt) = trackingResults(SVchannel(sat));
      
      D30StarArray = IP(SVchannel(sat),preambleLocations(Knt) - samplesPerBit:preambleLocations(Knt) - 1);
      D30StarArray = D30StarArray > 0;
      D30Star(Knt) = round(mean(D30StarArray));
    
      Knt = Knt + 1;
      
      end % if (threshold < 2000)
         
    end % for sat = 1:1:length(SVchannel)
else
    preambleLocations = NaN;
    D30Star = NaN;
    filteredResults = NaN;
end

%--------------------------------------------------------------------------

% End of GPS L1 Find Preambles Function

end % function [preambleLocations,D30Star,Filtered_Results] = ...

%--------------------------------------------------------------------------