function [nav_results] = runNav(settings,track_results)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here

if settings.load_nav_results

    load("acq_and_track\include\MATFiles\" + convertCharsToStrings(settings.load_nav_results_name));

else

    % initializations and allocations
    ch = length(track_results);
    totalEpochs = settings.T_periods;
    preambleLocations = zeros(ch,1);
    pseudoranges = zeros(ch,1);
    pseudorangeRates = zeros(ch,1);
    transmitTime = NaN(ch,1);
    posSV = zeros(ch,3);
    clkBias = zeros(ch,1);
    nav_results.transmitTimeAbsoluteSample = zeros(ch,settings.T_periods);
    nav_results.startingSampleNumber = zeros(ch,1);
    nav_results.transmitTime = NaN(ch,settings.T_periods);
    nav_results.receiveTime = NaN(1,settings.T_periods);

    % find preamble locations and ephemeris
    for SV = 1:ch
        [preambleLocations(SV),D30Star(SV),~] = gpsL1findPreambles(track_results(SV),settings.T);
        [ephem(SV),~,preambleLocations(SV),TOW,~] = gpsL1decodeEphemeris_watts(track_results(SV),preambleLocations(SV),D30Star(SV),settings.T);
    end

    % find first instance of subframe
    [firstPreambleEpoch,~] = max(preambleLocations);
    % nav_results.preambleDifferences = firstPreambleEpoch-preambleLocations;

    % find the next 20 ms frame epoch
    msDiff = mod(firstPreambleEpoch,20);
    nextFrameEpoch = firstPreambleEpoch + (20-msDiff);

    % channelEpochDifferences = mod(nextFrameEpoch - preambleLocations, 20);
    channelEpochDifferences = nextFrameEpoch - preambleLocations;


    navEpochs = nextFrameEpoch:totalEpochs;

    nav_results.msEpochChannelCounter = preambleLocations;

    % initalizations
    totalNavEpochs = length(navEpochs);
    userPosECEF = zeros(totalNavEpochs,4);
    userPosLLA = zeros(totalNavEpochs,3);
    Xu_save = zeros(8,totalNavEpochs);
    loopClosureAbsoluteSample = zeros(ch,1);
    deltaSample = zeros(ch,1);
    deltaTime = zeros(ch,1);

    % initialize receive time
    ms_count = 0;
    TOW = TOW; % + ((20-msDiff)/1000);
    TOWms = TOW; % + ((20-msDiff)/1000);

    receiveTime = TOW + 0.070; % + ((20-msDiff)/1000);

    % loop through epochs
    for nav_epoch = navEpochs

        receiveTime = receiveTime + 0.001;

        if nav_epoch == navEpochs(end)
            fprintf('')
        end

        % loop through satellites
        for SV = 1:ch

            nav_results.msEpochChannelCounter(SV) = nav_results.msEpochChannelCounter(SV) + 1;

            % propagate satellite transmit time
            deltaSample(SV) = track_results(1).common_sample_number(nav_epoch) - track_results(SV).loopClosureAbsoluteSample(nav_epoch-channelEpochDifferences(SV));

            nav_results.lastAbsLoopSample(SV) = track_results(SV).loopClosureAbsoluteSample(nav_epoch-channelEpochDifferences(SV));

            deltaTime(SV) = (deltaSample(SV) / settings.fs);

            transmitTime(SV) = TOW + (ms_count/1000) + deltaTime(SV);
            TOWms = TOW + (ms_count/1000);

            loopClosureAbsoluteSample(SV) = track_results(SV).loopClosureAbsoluteSample(nav_epoch);

            % calculate pseudoranges
            pseudoranges(SV) = settings.c*(receiveTime - transmitTime(SV));

            % calculates satellite position and clock bias
            [posSV(SV,:),velSV(SV,:),clkBias(SV),~] = gpsL1satellitePos(ephem(SV),TOW,pseudoranges(SV),receiveTime);

            % correct pseudoranges with satellite clock bias
            pseudoranges(SV) = pseudoranges(SV) + settings.c*(clkBias(SV));
            pseudorangeRates(SV) = -settings.wave_length*track_results(SV).dopp_freq(nav_epoch-channelEpochDifferences(SV));

        end

        if nav_epoch == navEpochs(end)

            for k = 1:ch
                % if (nav_epoch-channelEpochDifferences(k)+20) <= navEpochs(end)
                    % nav_results.startingSampleNumber(k) = track_results(SV).loopClosureAbsoluteSample(nav_epoch-channelEpochDifferences(k)+20);
                % else
                    nav_results.startingSampleNumber(k) = track_results(k).loopClosureAbsoluteSample(nav_epoch-channelEpochDifferences(k));
                % end
            end
        
        end

        % propagate ms count in time
        ms_count = ms_count + 1;

        W = eye(ch);
        Xs = [posSV, zeros(ch,1), velSV, zeros(ch,1)];
        Xu = zeros(8,1);
        Xu = LeastSquaresPosAndVel(pseudoranges,pseudorangeRates,Xs,Xu,W);
        receiveTime = receiveTime - Xu(7)/settings.c;
        userPosECEF(ms_count,:) = Xu(1:2:7)';
        userPosLLA(ms_count,:) = ecef2lla(userPosECEF(ms_count,1:3));
        Xu_save(:,ms_count) = Xu;

        % save variables to struct
        nav_results.receiveTime(nav_epoch) = receiveTime;
        nav_results.transmitTime(:,nav_epoch) = transmitTime;
        nav_results.userPosECEF(ms_count,:) = userPosECEF(ms_count,:);
        nav_results.userPosLLA(ms_count,:) = userPosLLA(ms_count,:);


    end

    % save variables to struct
    nav_results.originalTOW = TOW;
    nav_results.preambleLocations = preambleLocations;
    nav_results.ephem = ephem;
    nav_results.Xu_save = Xu_save;
    nav_results.TOWms = TOWms;
    nav_results.ms_count = ms_count;
    nav_results.deltaSample = deltaSample;
    nav_results.deltaTime = deltaTime;

    nav_results.avgECEF = [mean(Xu_save(1,:)); mean(Xu_save(3,:)); mean(Xu_save(5,:))];
    nav_results.avgLLA = ecef2lla(nav_results.avgECEF');

    nav_results.pseudoranges = pseudoranges;

    if settings.save_nav_results
        save('acq_and_track\include\MATFiles\'+convertCharsToStrings(settings.save_nav_results_name), 'nav_results', '-mat')
    end

end








% if settings.load_nav_results
%
%     load("acq_and_track\include\MATFiles\" + convertCharsToStrings(settings.load_nav_results_name));
%
% else
%
%     % initializations and allocations
%     ch = length(track_results);
%     totalEpochs = settings.T_periods;
%     samp_per_chip = settings.fs/settings.fc;
%     preambleLocations = zeros(ch,1);
%     pseudoranges = zeros(ch,1);
%     pseudorangeRates = zeros(ch,1);
%     transmitTime = NaN(ch,1);
%     posSV = zeros(ch,3);
%     clkBias = zeros(ch,1);
%     nav_results.transmitTimeAbsoluteSample = zeros(ch,settings.T_periods);
%     nav_results.transmitTime = NaN(ch,settings.T_periods);
%     nav_results.receiveTime = NaN(1,settings.T_periods);
%
%     % find preamble locations and ephemeris
%     for SV = 1:ch
%         [preambleLocations(SV),D30Star(SV),~] = gpsL1findPreambles(track_results(SV),settings.T);
%     end
%
%     for SV = 1:ch
%         [ephem(SV),~,preambleLocations(SV),TOW,~] = gpsL1decodeEphemeris_watts(track_results(SV),preambleLocations(SV),D30Star(SV),settings.T);
%     end
%
%     % figure()
%     % len1 = 19 + (10*20);
%     % plot(track_results(1).bits(preambleLocations(1)+30000:preambleLocations(1)+len1+30000),'.')
%
%     % bitTransitionMS = [8 0 16 1 14 10 17 2 17 11];
%     %
%     % bitDifferences = (mod(preambleLocations,20)-2);
%     %
%     % preambleLocations = preambleLocations; % + bitDifferences;
%
%     % preambleLocations = preambleLocations - 2;
%
%     % TOW = TOW - 0.002;
%
%
%
%     % find first instance of subframe
%     [firstPreambleEpoch,~] = max(preambleLocations);
%     % firstPreambleEpoch = firstPreambleEpoch-2;
%     nav_results.preambleDifferences = firstPreambleEpoch-preambleLocations;
%     navEpochs = firstPreambleEpoch:totalEpochs;
%
%
%     nav_results.msEpochChannelCounter = preambleLocations;
%
%
%
%     % bitTransitionMS = [8 0 16 1 14 10 17 2 17 11];
%     %
%     % [navBitIdx] = synchToNavBit(settings,track_results);
%     %
%     % secondsNavBitIdx = 20-navBitIdx;
%
%     % initalizations
%     totalNavEpochs = length(navEpochs);
%     userPosECEF = zeros(totalNavEpochs,4);
%     userPosLLA = zeros(totalNavEpochs,3);
%     Xu_save = zeros(8,totalNavEpochs);
%     loopClosureAbsoluteSample = zeros(ch,1);
%     deltaSample = zeros(ch,1);
%     deltaTime = zeros(ch,1);
%
%     % initialize receive time
%     ms_count = 0;
%     TOWms = TOW;
%
%     receiveTime = TOW + 0.070;
%
%     % loop through epochs
%     for nav_epoch = navEpochs
%
%         receiveTime = receiveTime + 0.001;
%
%         if nav_epoch == navEpochs(end)
%             fprintf('')
%         end
%
%         % loop through satellites
%         for SV = 1:ch
%
%             nav_results.msEpochChannelCounter(SV) = nav_results.msEpochChannelCounter(SV) + 1;
%
%             % propagate satellite transmit time
%             deltaSample(SV) = track_results(1).common_sample_number(nav_epoch) - track_results(SV).loopClosureAbsoluteSample(preambleLocations(SV)+ms_count);
%
%             nav_results.lastAbsLoopSample(SV) = track_results(SV).loopClosureAbsoluteSample(preambleLocations(SV)+ms_count);
%
%             deltaTime(SV) = (deltaSample(SV) / settings.fs);
%
%             transmitTime(SV) = TOW + (ms_count/1000) + deltaTime(SV);
%             TOWms = TOW + (ms_count/1000);
%
%             loopClosureAbsoluteSample(SV) = track_results(SV).loopClosureAbsoluteSample(nav_epoch);
%
%             % calculate pseudoranges
%             pseudoranges(SV) = settings.c*(receiveTime - transmitTime(SV));
%
%             % calculates satellite position and clock bias
%             [posSV(SV,:),velSV(SV,:),clkBias(SV),~] = gpsL1satellitePos(ephem(SV),TOW,pseudoranges(SV),receiveTime);
%
%             % correct pseudoranges with satellite clock bias
%             pseudoranges(SV) = pseudoranges(SV) + settings.c*(clkBias(SV));
%             pseudorangeRates(SV) = -settings.wave_length*track_results(SV).dopp_freq(preambleLocations(SV)+ms_count);
%
%         end
%
%         % propagate ms count in time
%         ms_count = ms_count + 1;
%
%         W = eye(ch);
%         Xs = [posSV, zeros(ch,1), velSV, zeros(ch,1)];
%         Xu = zeros(8,1);
%         Xu = LeastSquaresPosAndVel(pseudoranges,pseudorangeRates,Xs,Xu,W);
%         % receiveTime = receiveTime - Xu(7)/settings.c;
%         userPosECEF(ms_count,:) = Xu(1:2:7)';
%         userPosLLA(ms_count,:) = ecef2lla(userPosECEF(ms_count,1:3));
%         Xu_save(:,ms_count) = Xu;
%
%         % save variables to struct
%         nav_results.receiveTime(nav_epoch) = receiveTime;
%         nav_results.transmitTime(:,nav_epoch) = transmitTime;
%         nav_results.userPosECEF(ms_count,:) = userPosECEF(ms_count,:);
%         nav_results.userPosLLA(ms_count,:) = userPosLLA(ms_count,:);
%
%
%     end
%
%     % save variables to struct
%     nav_results.originalTOW = TOW;
%     nav_results.preambleLocations = preambleLocations;
%     nav_results.ephem = ephem;
%     nav_results.Xu_save = Xu_save;
%     nav_results.TOWms = TOWms;
%     nav_results.ms_count = ms_count;
%     nav_results.deltaSample = deltaSample;
%
%     nav_results.avgECEF = [mean(Xu_save(1,:)); mean(Xu_save(3,:)); mean(Xu_save(5,:))];
%     nav_results.avgLLA = ecef2lla(nav_results.avgECEF');
%
%     nav_results.pseudoranges = pseudoranges;
%
%     if settings.save_nav_results
%         save('acq_and_track\include\MATFiles\'+convertCharsToStrings(settings.save_nav_results_name), 'nav_results', '-mat')
%     end
%
% end


end