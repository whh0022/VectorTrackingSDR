clc; clear all; close all; format long g

addpath(genpath("C:\Users\whh0022\Documents\VectorTrackingSDR\acq_and_track"));

settings = init_settings();


%% BASE STATION

fprintf('~~~~~ SCALAR TRACKING ~~~~~\n')

% settings.file_name = "C:\Users\whh0022\Documents\Thesis\paper\Data\mriBaseStation_11_06_2025_2pm_12_5MHz_90sec_clean.iq";
settings.file_name = "C:\Users\whh0022\Documents\Thesis\paper\Data\mriBaseStation_11_06_2025_2pm_12_5MHz_90sec_clean_v2.iq";
% settings.file_name = "C:\Users\whh0022\Documents\Thesis\paper\Data\different_baselines\rcvr500mEast_11_06_2025_2pm_12_5MHz_90sec_clean.iq";
% settings.file_name = "D:\Hendrix_IQ_Collection\hendrix_11_14_2025_1_30pm_5MHz_patchAntenna.iq";
settings.T_periods        = 40000;
settings.fs               = 12.5e6;
settings.samples_per_chip = settings.fs/settings.fc;
settings.num_samples      = floor(settings.T*settings.fs);
settings.chip_range       = 1:settings.num_samples;
settings.skip_seconds     = 1;
settings.fll_bn           = 0;
settings.dll_bn           = 1;
settings.pll_bn           = 30;

% acquisition parameters
settings.load_acq_results      =  true;
settings.save_acq_results      =  true;
settings.save_acq_results_name = 'base_acq.mat';
settings.load_acq_results_name = 'base_acq.mat';
settings.plot_acqusition       =  false;
settings.plot_acq_metric       =  false;

% tracking parameters
settings.load_track_results      =  true;
settings.save_track_results      =  true;
settings.save_track_results_name = 'base_track.mat';
settings.load_track_results_name = 'base_track.mat';
settings.plot_tracking           =  false;

% navigation parameters
settings.load_nav_results      =  true;
settings.save_nav_results      =  true;
settings.save_nav_results_name = 'base_nav.mat';
settings.load_nav_results_name = 'base_nav.mat';

% initialize base station struct
scalar_results = struct('track_results', struct, ...
                        'acq_results'  , struct, ...
                        'nav_results'  , struct);

% track or load base station
[track_results,acq_results] = runSDR(settings);

% decode track results ephemeris and determine position solution
nav_results = runNav(settings, track_results);

% load base truth csv's
% filepath = "\\hogweed\gavlab\users\Hendrix Hubbard\Data\baseStation\mriBaseStation_12_5MHz_3min_2pm_092262025_NEW_clean_truth\receiver_antenna.csv";
% [baseTruth] = parseReceiverData(filepath,settings);
% baseTruth.ned = [0 0 0];

% % plot base station position
figure()
% geoplot(nav_results.userPosLLA(:,1),nav_results.userPosLLA(:,2),'b*','MarkerSize',20,'LineWidth',2)
% hold on
geoplot(mean(nav_results.userPosLLA(:,1)),mean(nav_results.userPosLLA(:,2)),'r*','MarkerSize',20,'LineWidth',2)
geobasemap satellite
sgtitle('Base Station from Tracking')

% track_results(2:end) = [];


%% TRUTH FILES

% filepath = "C:\Users\whh0022\Documents\Thesis\paper\Data\mriBaseStation_11_06_2025_2pm_12_5MHz_90sec_clean_v2_truth\receiver_antenna.csv";
% filepath = "C:\Users\whh0022\Documents\Thesis\paper\Data\different_baselines\rcvr500mEast_11_06_2025_2pm_12_5MHz_90sec_clean_truth\receiver_antenna.csv";
% filepath = "C:\Users\whh0022\Documents\Thesis\paper\Data\different_baselines\rcvr1000mEast_11_06_2025_2pm_12_5MHz_90sec_clean_truth\receiver_antenna.csv";
% filepath = "C:\Users\whh0022\Documents\Thesis\paper\Data\different_baselines\rcvr2000mEast_11_06_2025_2pm_12_5MHz_90sec_clean_truth\receiver_antenna.csv";
% filepath = "C:\Users\whh0022\Documents\Thesis\paper\Data\different_baselines\rcvr1500mEast_11_06_2025_2pm_12_5MHz_90sec_clean_truth\receiver_antenna.csv";
% filepath = "C:\Users\whh0022\Documents\Thesis\paper\Data\different_baselines\rcvr1250mEast_11_06_2025_2pm_12_5MHz_90sec_clean_truth\receiver_antenna.csv";

% filepath = "C:\Users\whh0022\Documents\Thesis\paper\Data\different_baselines\rcvr500mEast_11_06_2025_2pm_12_5MHz_90sec_noAtmosphere_clean_truth\receiver_antenna.csv";
% filepath = "C:\Users\whh0022\Documents\Thesis\paper\Data\different_baselines\rcvr500mEast_11_06_2025_2pm_12_5MHz_90sec_extraLLAPrecision_clean_truth\receiver_antenna.csv";

% filepath = "C:\Users\whh0022\Documents\Thesis\paper\Data\accelerations\rcvr_acceleration1g_11_06_2025_2pm_12_5MHz_120sec_clean_truth\receiver_antenna.csv";

% filepath = "C:\Users\whh0022\Documents\Thesis\paper\Data\accelerations\rcvr_acceleration1g_11_06_2025_2pm_12_5MHz_90sec_clean_41static\receiver_antenna.csv";

% [roverTruth]       = parseReceiverData(filepath,settings);
% roverTruthStartIdx = settings.skip_seconds*1000 + 1;
% roverTruthEndIdx   = roverTruthStartIdx - 1 + settings.T_periods*20;

% track_results(2:end) = [];


%% Select Rover IQ File

fprintf('~~~~~ VECTOR TRACKING ~~~~~\n')

% Parameters and Initalizations
fprintf('Running Sim ... \n')

% acquisition parameters
settings.T_periods    = 300;
settings.skip_seconds = 41;
settings.T            = 0.02;

settings.dynamic_model = "constant_velocity";

settings.samples_per_code = settings.fs*settings.T;

settings.use_cn0_correlators = false;
settings.early_late_spc      = 0.5;
settings.vearly_vlate_spc    = 1;
settings.tap_vector = [50 110 150 225 310 400 495 600 720 805 900 980];     % chips

settings.use_extra_dll_correlators = false;
settings.dll_correlator_spc_vect   = [0.5 1 1.5 2 2.5];                     % chips

settings.fll_bn = 2;
settings.pll_bn = 15;

% initializations and seek in file
fid = fopen(sprintf('%s',settings.file_name));
fseek(fid,settings.skip_seconds*4*settings.fs,"bof");
ch = length(track_results);


if settings.dynamic_model == "constant_velocity"
    pos_indices = (1:2:5);
    vel_indices = (2:2:6);
elseif settings.dynamic_model == "constant_acceleration"
    pos_indices = (1:3:7);
    vel_indices = (2:3:8);
else
    error("Incorrect Dynamic Model")
end

% [track_results] = initializeVectorTrackingParameters(settings,base);
% [track_results] = initializeVectorTrackingParametersRegular(settings,track_results,nav_results);

% define process noise covariance matrix
T    = settings.T;
h0   = 2e-21;
h2   = 3e-24;


[A,Q,P,X] = initializeKalmanMatrices(settings,nav_results);






[doppler,codeError,dopplerError,rawPseudoranges,Fcode,deltaTime,O] = deal(zeros(ch,1));
I = ones(ch,1);

% get most recent TOW and initialize receive time
TOWms = nav_results.TOWms;
receiveTime  = nav_results.receiveTime(end);
transmitTime = nav_results.transmitTime(:,end);

% for SV = 1:length(track_results)
    % track_results(SV).code_freq(track_results(SV).epoch_iter+1) = track_results(SV).code_freq(track_results(SV).epoch_iter);
    % track_results(SV).dopp_freq(track_results(SV).epoch_iter+1) = track_results(SV).dopp_freq(track_results(SV).epoch_iter);
    % track_results(SV).dopp_freq_error(track_results(SV).epoch_iter+1) = track_results(SV).dopp_freq_error(end);
    % track_results(SV).vel_dll_sum(track_results(SV).epoch_iter) = track_results(SV).vel_dll_sum(end);
    % track_results(SV).acc_sum(track_results(SV).epoch_iter) = track_results(SV).acc_sum(end);
    % track_results(SV).vel_sum(track_results(SV).epoch_iter) = track_results(SV).dopp_freq(track_results(SV).epoch_iter);

    % extraSamples(SV) = nav_results.lastAbsLoopSample(SV)-(firstCommonSamp-(settings.fs*settings.T));
    % bitTransitionMS(SV) = ceil(extraSamples(SV)/(settings.fs*0.001));
    % track_results(SV).bitTransition = bitTransitionMS(SV);

    % samplesPerCode(SV) = ceil((settings.Lc*20-track_results(SV).rem_code_phase(end))*track_results(SV).samples_per_chip);
    % track_results(SV).pred_sample_end = nav_results.lastAbsLoopSample(SV) + samplesPerCode(SV);
    
    % track_results(SV).idx_start = 1;
    % track_results(SV).idx_end = track_results(SV).pred_sample_end - ftell(fid)/4;
    % track_results(SV).code_idx = track_results(SV).rem_code_phase(end) : track_results(SV).chips_per_sample : (settings.fs*settings.T-1)/track_results(SV).samples_per_chip + track_results(SV).rem_code_phase(end);
    % track_results(SV).code_idx_end = track_results(SV).code_idx_start + (track_results(SV).idx_end-track_results(SV).idx_start);
% end

lastCommonSampleNumber = track_results(1).lastCommonSampleNumber;

% bitTransitionMS = [6 18 14 19 12 8 15 20 15 9]+2;
% bitTransitionMS = [8 20 16 21 14 10 17 22 17 11];
% bitTransitionMS = [8 0 16 1 14 10 17 2 17 11];
% bitTransitionMS = [8 0 16 1 14 10 17 2 17 11];
% bitTransitionMS = [7 19 15 0 13 9 16 1 16 11];

bitTransitionMS = mod(nav_results.preambleLocations,20)-2;
% bitTransitionMS = 8;

% fprintf('\n Bit Transition \n')

% calculate how many bits left are needed to finish the 20 ms nav bit
% nav_results.msEpochChannelCounter

loopClosureSampleNumber = nav_results.startingSampleNumber;

% initializations for tracking loop indices
for SV = 1:ch

    track_results(SV).epoch_iter = track_results(SV).epoch_iter - 1;

    track_results(SV).Pc = 0;
    track_results(SV).Pn = 0;

    track_results(SV).M2_filt = 0;
    track_results(SV).M4_filt = 0;

    % this is to correlate the fraction of the nav bit from the last however many IP bits at the end of scalar
    test_IP = track_results(SV).IP(track_results(SV).epoch_iter-((20-bitTransitionMS(SV))-2):track_results(SV).epoch_iter);
    % test_IP(test_IP>1) = 1;
    % test_IP(test_IP<1) = -1;
    track_results(SV).IP_temp = track_results(SV).IP_temp + sum(test_IP);

    % disp(test_IP)

    test_QP = track_results(SV).QP(track_results(SV).epoch_iter-((20-bitTransitionMS(SV))-2):track_results(SV).epoch_iter);
    % test_QP(test_QP>1) = 1;
    % test_QP(test_QP<1) = -1;
    track_results(SV).QP_temp = track_results(SV).QP_temp + sum(test_QP);
    % fprintf('QP_temp : \n\n', track_results(SV).QP_temp)
    % disp(test_QP)

    % fprintf('\n\n')

    extraSamples(SV)                 = lastCommonSampleNumber - nav_results.lastAbsLoopSample(SV);

    track_results(SV).bitTransition = bitTransitionMS(SV);

    % new way lining up with what was the old preamble locs
    % samplesPerCode(SV)               = ceil((settings.Lc*20-track_results(SV).rem_code_phase(end))*track_results(SV).samples_per_chip);
    
    % old way with nav bit transitions
    samplesPerCode(SV)               = ceil((settings.Lc*bitTransitionMS(SV)-track_results(SV).rem_code_phase(end))*track_results(SV).samples_per_chip);
    track_results(SV).code_idx       = track_results(SV).rem_code_phase(end) : track_results(SV).chips_per_sample : (settings.fs*settings.T-1)/track_results(SV).samples_per_chip + track_results(SV).rem_code_phase(end);
    track_results(SV).code_idx_end   = track_results(SV).code_idx_end + samplesPerCode(SV);
    track_results(SV).idx_start      = 1;
    track_results(SV).idx_end        = 1 + (track_results(SV).code_idx_end - track_results(SV).code_idx_start);

    loopClosureSampleNumber(SV) = loopClosureSampleNumber(SV) + ceil((settings.Lc*20-track_results(SV).rem_code_phase(end))*track_results(SV).samples_per_chip);


    target_pred_sample_end(SV) = nav_results.lastAbsLoopSample(SV) + ceil((settings.Lc*settings.T*1000-track_results(SV).rem_code_phase(end))*track_results(SV).samples_per_chip);

    track_results(SV).pred_sample_end      = lastCommonSampleNumber + (track_results(SV).code_idx_end - track_results(SV).code_idx_start) + 1;
    track_results(SV).half_pred_sample_end = track_results(SV).pred_sample_end - floor(settings.fs*settings.T/2);


    % add these in for the scalar as well?
    track_results(SV).VIE = zeros(1,settings.T_periods);
    track_results(SV).VIL = zeros(1,settings.T_periods);
    track_results(SV).VQE = zeros(1,settings.T_periods);
    track_results(SV).VQL = zeros(1,settings.T_periods);
    track_results(SV).IE_extra = zeros(length(settings.dll_correlator_spc_vect),1);
    track_results(SV).IL_extra = zeros(length(settings.dll_correlator_spc_vect),1);
    track_results(SV).QE_extra = zeros(length(settings.dll_correlator_spc_vect),1);
    track_results(SV).QL_extra = zeros(length(settings.dll_correlator_spc_vect),1);
    track_results(SV).VIE_temp = 0;
    track_results(SV).VIL_temp = 0;
    track_results(SV).VQE_temp = 0;
    track_results(SV).VQL_temp = 0;
    track_results(SV).IE_temp_extra = zeros(length(settings.dll_correlator_spc_vect),1);
    track_results(SV).IL_temp_extra = zeros(length(settings.dll_correlator_spc_vect),1);
    track_results(SV).QE_temp_extra = zeros(length(settings.dll_correlator_spc_vect),1);
    track_results(SV).QL_temp_extra = zeros(length(settings.dll_correlator_spc_vect),1);

    % track_results(SV).vel_sum = track_results(SV).vel_sum;
    % track_results(SV).acc_sum = track_results(SV).acc_sum;

end


% track_results.half_length = 0;
% track_results.full_length = 0;
% track_results.total_length = 0;

% 5070 + (20*1493)

% receiveTime = receiveTime + 0.02;

%% Vector Tracking Loop

epochIter = 1;
ms20_count = 20;


% bitTest = [-2 -2 -2 18 -2 -2 -2 18 -2 -2]';

% receiveTime = receiveTime + 0.019;

% vector tracking integration period loop
for epoch = 1:settings.T_periods

    if mod(epoch,100) == 0
        fprintf('Epoch: %i\n',epoch)
    end

    % run 20 ms tracking loop
    [track_results,R,doppler,codeError,dopplerError,common_sample_number,loopClosureSampleNumber] = vectorLoop_20ms(settings,track_results,fid,loopClosureSampleNumber,epoch);

    if epoch > 1
        R = diag([0.00000001*ones(10,1); 0.00000001*ones(10,1)]) .* R;
    end

    % if epoch > 1
    %     R = diag([0.0000001*ones(10,1); 0.0000001*ones(10,1)]) .* R;       % sees good data bits on last channel
    % end

    % if epoch > 1
    %     R = diag([0.00001*ones(10,1); 0.00001*ones(10,1)]) .* R;
    % end

    deltaSample  = common_sample_number - loopClosureSampleNumber;
    deltaTime    = (deltaSample / settings.fs);
    transmitTime = TOWms + (ms20_count/1000) + deltaTime;
    receiveTime  = receiveTime + T;

    % construct pseudoranges
    rawPseudoranges = settings.c*(receiveTime-transmitTime);
    rawPseudorangeRates = -settings.wave_length*doppler;

    % adjust rover pseudoranges with clock bias
    [posSV, velSV, clkBiasSV] = gpsL1satellitePos(nav_results.ephem,0,rawPseudoranges,receiveTime);
    correctedPseudoranges = rawPseudoranges+clkBiasSV'*settings.c;

    % receiveTime = receiveTime - X(7)/settings.c;

    % [X1, raim_stat1] = getReceiverPos(posSV',rawPseudoranges);
    % disp(ecef2lla(X1(1:3)'))
    % [X2, raim_stat2] = getReceiverPos(posSV',correctedPseudoranges);
    % disp(ecef2lla(X2(1:3)'))

    % process update (propagate time)
    % if epoch > 1
    X = A*X;
    % end
    P = A*P*A'+Q;
    % end

    if settings.dynamic_model == "constant_velocity"
        % line of sight vector
        los = sqrt((posSV(:,1)-X(1)).^2 + (posSV(:,2)-X(3)).^2 + (posSV(:,3)-X(5)).^2);
        ux = (posSV(:,1) - X(1))./los;
        uy = (posSV(:,2) - X(3))./los;
        uz = (posSV(:,3) - X(5))./los;

        % estimate pseudorange and pseudorange rates
        estPseudoranges = los + X(7) - settings.c*clkBiasSV';
        estPseudorangeRates = ux.*(velSV(:,1)-X(2)) + uy.*(velSV(:,2)-X(4)) + uz.*(velSV(:,3)-X(6)) + X(8);

        H = [-ux, O, -uy, O, -uz, O, I, O; O , -ux, O, -uy, O, -uz, O, I];

    elseif settings.dynamic_model == "constant_acceleration"
    % line of sight vector
        los = sqrt((posSV(:,1)-X(1)).^2 + (posSV(:,2)-X(4)).^2 + (posSV(:,3)-X(7)).^2);
        ux = (posSV(:,1) - X(1))./los;
        uy = (posSV(:,2) - X(4))./los;
        uz = (posSV(:,3) - X(7))./los;

        % estimate pseudorange and pseudorange rates
        estPseudoranges = los + X(10) - settings.c*clkBiasSV';
        estPseudorangeRates = ux.*(velSV(:,1)-X(2)) + uy.*(velSV(:,2)-X(5)) + uz.*(velSV(:,3)-X(8)) + X(11);

         H = [-ux, O, O, -uy, O, O, -uz, O, O, I, O; O, -ux, O, O, -uy, O, O, -uz, O, O, I];
    end

    % update H
    % H = [-ux, O, -uy, O, -uz, O, I, O; O , -ux, O, -uy, O, -uz, O, I];
    % H = [-ux, O, O, -uy, O, O, -uz, O, O, I, O; O, -ux, O, O, -uy, O, O, -uz, O, O, I];

    % update Y (residuals / innovation)
    delPseudoranges = rawPseudoranges - estPseudoranges;
    delPseudorangeRates = rawPseudorangeRates - estPseudorangeRates;
    Y = [-settings.chip_width*codeError + delPseudoranges; -(settings.wave_length)*dopplerError + delPseudorangeRates];            % innovation matrix
    % Y = [-settings.chip_width*codeError; -(settings.wave_length)*dopplerError];                                                   % innovation matrix

    % measurement update (correct)
    S = (H*P*H'+R);
    L = P*H'*(S^(-1));
    X = X + L*Y;
    P = (eye(length(X))-L*H)*P;
    % X = X + L*(Y-H*X);

    % receiveTime = receiveTime - X(7)/settings.c;

    % ~~~~~ propagate time and predict ~~~~~ %
    % [track_results,~,doppler]   = VFLL(settings,track_results,nav_results.ephem,X,A,receiveTime,transmitTime,posSV,velSV,clkBiasSV',estPseudoranges);
    % [track_results,~,Fcode]     = VDLL(settings,track_results,nav_results.ephem,X,A,receiveTime,transmitTime,posSV,velSV,clkBiasSV',rawPseudoranges,estPseudoranges);
    [track_results,Fcode,doppler] = VDFLL(settings,track_results,nav_results.ephem,X,A,receiveTime,codeError,rawPseudoranges,estPseudoranges,correctedPseudoranges);

    % apply vdfll outputs to next tracking loop epoch
    for SV = 1:ch
        track_results(SV).code_freq(track_results(SV).epoch_iter+1) = Fcode(SV);
        track_results(SV).dopp_freq(track_results(SV).epoch_iter+1) = doppler(SV);

        spc_save(SV,epoch) = track_results(SV).samples_per_code;
    end

    % save out variables
    R_sigmas(:,epochIter)          = sqrt(diag(R));
    S_trace_save(epochIter)        = trace(S);
    Y_trace_save(epochIter)        = trace(Y.*Y');
    P_save(:,epochIter)            = sqrt(diag(P));
    Y_save(:,epochIter)            = Y;
    Y_norm_save(epochIter)         = sqrt(Y'*(S^(-1))*Y);
    X_save(:,epochIter)            = X;
    lla_save(epochIter,:)          = ecef2lla(X(pos_indices)');
    vel_save(epochIter,:)          = norm(X(vel_indices));
    % ned_save(epochIter,:)          = lla2ned(lla_save(epochIter,:),roverTruth.lla_origin,'ellipsoid');
    codeError_save(:,epochIter)    = codeError;
    dopplerError_save(:,epochIter) = dopplerError;
    delPseudoranges_save(:,epochIter) = delPseudoranges;
    delPseudorangeRates_save(:,epochIter) = delPseudorangeRates;


    epochIter = epochIter + 1;
    ms20_count = ms20_count + 20;

end

fprintf('\n\nSkipped %.4f seconds into the file and processed vector tracking for %.4f seconds for a total of %.4f seconds\n\n',settings.skip_seconds,(ftell(fid)/4)/settings.fs,settings.T_periods*settings.T)

fclose(fid);

figure()
plot(X_save(end-1,:),'.')
title("clock bias")

% for SV = 1:ch
%     figure()
%     plot(diff(track_results(SV).carrier_phase_error),'.')
% end

for SV = 1:ch

    I_ = track_results(SV).IP(40001:end);
    Q_ = track_results(SV).QP(40001:end);

    % Ensure column vectors
    I_ = I_(:);
    Q_ = Q_(:);

    % Remove low-amplitude points (optional but recommended)
    mag = sqrt(I_.^2 + Q_.^2);
    valid = mag > 0.1 * median(mag);  % threshold
    I_ = I_(valid);
    Q_ = Q_(valid);

    % Compute carrier phase
    phi = atan2(Q_, I_);

    % % Unwrap phase
    % phi_unwrapped = unwrap(phi);
    % 
    % % Phase difference
    % dphi = diff(phi_unwrapped);
    % 
    % % Instantaneous residual Doppler
    % f_res_inst = dphi / (2*pi*T);
    % 
    % % Robust mean (median works well)
    % f_res = median(f_res_inst);

    % ----- NEW CODE -----
    N = 10;   % number of epochs (10 × 20 ms = 200 ms)
    
    phi = unwrap(atan2(Q_, I_));
    
    % Multi-epoch phase difference
    dphi = phi(N+1:end) - phi(1:end-N);
    
    % Residual Doppler estimate
    f_res_inst = dphi / (2*pi*N*T);
    
    % Robust mean
    f_res(SV) = median(f_res_inst);


end

%% Statistics and Plotting

% % % % % [position_time_stats] = calcPositionAndTimeStats(ned_save,roverTruth.ned(roverTruthStartIdx:settings.T*1000:roverTruthEndIdx,:));
% % % % 
% % % % % calculate average CN0
% % % % % avgCN0 = mean2(nonzeros(vertcat(track_results.CN0_dB)));
% % % % % avgCN0Old = mean2(nonzeros(vertcat(track_results.CN0_m2m4)));
% % % % % 
% % % % % fprintf('---------- Stats ----------\n')
% % % % % fprintf('Average CN0:                 %.2f dB-Hz\n',    avgCN0)
% % % % % fprintf('Average CN0 Old:             %.2f dB-Hz\n\n',  avgCN0Old)
% % % % % 
% % % % % fprintf('3D Results: \n')
% % % % % fprintf('To reach sub 10 meter error: %.2f seconds\n'  ,position_time_stats.tenMinTime)
% % % % % fprintf('To reach sub  5 meter error: %.2f seconds\n'  ,position_time_stats.fiveMinTime)
% % % % % fprintf('To reach sub  2 meter error: %.2f seconds\n\n',position_time_stats.twoMinTime)
% % % % % 
% % % % % fprintf('2D Results: \n')
% % % % % fprintf('To reach sub 10 meter error: %.2f seconds\n'  ,position_time_stats.tenMinTime2D)
% % % % % fprintf('To reach sub  5 meter error: %.2f seconds\n'  ,position_time_stats.fiveMinTime2D)
% % % % % fprintf('To reach sub  2 meter error: %.2f seconds\n\n',position_time_stats.twoMinTime2D)
% % % % 
% % % % % Plotting
plot_tracking(settings,track_results,ch)
% % % % 
% Position and Altitude
figure()
subplot(3,1,1:2)
geoplot(nav_results.avgLLA(1),nav_results.avgLLA(2),'bx','MarkerSize',20,'LineWidth',2)
hold on
geoplot(settings.mri_truth_lla(1),settings.mri_truth_lla(2),'k*','MarkerSize',20,'LineWidth',2)
hold on
geoplot(lla_save(:,1),lla_save(:,2),'x-','Color','red','MarkerSize',10,'LineWidth',2)
hold on
geoplot(lla_save(end,1),lla_save(end,2),'x-','Color','cyan','MarkerSize',10,'LineWidth',2)
hold on
% geoplot(roverTruth.lla(roverTruthStartIdx:settings.T*1000:roverTruthEndIdx,1),roverTruth.lla(roverTruthStartIdx:settings.T*1000:roverTruthEndIdx,2),'.-','Color','blue','MarkerSize',20,'LineWidth',2)
% hold on
% geoplot(roverTruth.lla(roverTruthEndIdx,1),roverTruth.lla(roverTruthEndIdx,2),'.-','Color','green','MarkerSize',20,'LineWidth',2)
legend('Base Station','MRI Truth','Vector Tracking','Last VT Epoch')
geobasemap satellite

subplot(3,1,3)
% plot(roverTruth.lla(roverTruthStartIdx:settings.T*1000:roverTruthEndIdx,3),'.')
% hold on
plot(lla_save(:,3),'.')
grid on
legend("Vector Tracking")
ylabel('Altitude (m)')
xlabel('Epochs (T=20ms)');
% % % % 
% % % % % % NED Position and Error
% % % % % figure(); sgtitle('NED Position')
% % % % % subplot(3,2,1)
% % % % % plot(roverTruth.ned(roverTruthStartIdx:settings.T*1000:roverTruthEndIdx,1),'b.','LineWidth',2)
% % % % % hold on
% % % % % plot(ned_save(:,1),'r.','LineWidth',2)
% % % % % grid on
% % % % % ylabel('X [m]')
% % % % % title('Position')
% % % % % legend('Truth','Vector Tracking')
% % % % % subplot(3,2,2)
% % % % % plot(ned_save(:,1) - roverTruth.ned(roverTruthStartIdx:settings.T*1000:roverTruthEndIdx,1),'.','LineWidth',2)
% % % % % title('Error')
% % % % % grid on
% % % % % 
% % % % % subplot(3,2,3)
% % % % % plot(roverTruth.ned(roverTruthStartIdx:settings.T*1000:roverTruthEndIdx,2),'b.','LineWidth',2)
% % % % % hold on
% % % % % plot(ned_save(:,2),'r.','LineWidth',2)
% % % % % grid on
% % % % % ylabel('Y [m]')
% % % % % subplot(3,2,4)
% % % % % plot(ned_save(:,2) - roverTruth.ned(roverTruthStartIdx:settings.T*1000:roverTruthEndIdx,2),'.','LineWidth',2)
% % % % % grid on
% % % % % 
% % % % % subplot(3,2,5)
% % % % % plot(roverTruth.ned(roverTruthStartIdx:settings.T*1000:roverTruthEndIdx,3),'b.','LineWidth',2)
% % % % % hold on
% % % % % plot(ned_save(:,3),'r.','LineWidth',2)
% % % % % xlabel('Epochs (T=20ms)');
% % % % % grid on
% % % % % ylabel('Z [m]')
% % % % % subplot(3,2,6)
% % % % % plot(ned_save(:,3) - roverTruth.ned(roverTruthStartIdx:settings.T*1000:roverTruthEndIdx,3),'.','LineWidth',2)
% % % % % grid on
% % % % % xlabel('Epochs (T=20ms)');
% % % % 
% Innovation and Code / Dopppler Error
figure()
subplot(2,2,[1,3])
plot(Y_save','.')
xlabel('Epochs (T=20ms)');
grid on
title('Y')
subplot(2,2,2)
plot(codeError_save','.')
grid on
title('Code Error')
subplot(2,2,4)
plot(dopplerError_save','.')
grid on
title('Doppler Error')
xlabel('Epochs (T=20ms)');
% % % % 
% Velocity
figure()
% hold on
% plot(vecnorm(roverTruth.ned(roverTruthStartIdx:settings.T*1000:roverTruthEndIdx,:),1,2),'.')
plot(vel_save,'.')
grid on
title('Velocity')
xlabel('Epochs (T=20ms)'); ylabel('Velocity (m/s)')
% legend('Truth','VT')
% % % % 
figure()
plot(S_trace_save,'.')
hold on
plot(Y_trace_save,'.')
xlabel('Epochs (T=20ms)')
title('S and Y trace')
% % % % 

% % % %
figure()
subplot(2,1,1)
plot(delPseudoranges_save','.')
subplot(2,1,2)
plot(delPseudorangeRates_save','.')
sgtitle("del psr and psr rates")
% % % %
% for SV = 1:ch
%     figure()
%     subplot(3,1,1)
%     hold on
%     plot(track_results(SV).VIE)
%     plot(track_results(SV).IE)
%     plot(track_results(SV).IP)
%     plot(track_results(SV).IL)
%     plot(track_results(SV).VIL)
%     legend('VIE','IE','IP','IL','VIL')
%     subplot(3,1,2)
%     hold on
%     plot(track_results(SV).VQE)
%     plot(track_results(SV).QE)
%     plot(track_results(SV).QP)
%     plot(track_results(SV).QL)
%     plot(track_results(SV).VQL)
%     legend('QIE','QE','QP','QL','VQL')
%     subplot(3,1,3)
%     hold on
%     plot(track_results(SV).VQE)
%     plot(track_results(SV).VQL)
%     plot(track_results(SV).VIE)
%     plot(track_results(SV).VIL)
%     legend('VQE','VQL','VIE','VIL')
% end
% % % % 
% % % % % for SV = 1:ch
% % % % %     figure()
% % % % %     subplot(2,1,1)
% % % % %     hold on
% % % % %     plot(track_results(SV).VIE)
% % % % %     plot(track_results(SV).IE)
% % % % %     plot(track_results(SV).IP)
% % % % %     plot(track_results(SV).IL)
% % % % %     plot(track_results(SV).VIL)
% % % % %     legend('VIE','IE','IP','IL','VIL')
% % % % %     ylabel('Correlation'); grid on
% % % % % 
% % % % %     subplot(2,1,2)
% % % % %     hold on
% % % % %     plot(track_results(SV).VQE)
% % % % %     plot(track_results(SV).VQL)
% % % % %     plot(track_results(SV).VIE)
% % % % %     plot(track_results(SV).VIL)
% % % % %     legend('VQE','VQL','VIE','VIL')
% % % % %     ylabel('Correlation'); grid on
% % % % %     xlabel('Epochs (T=20ms)');
% % % % % end
% % % % 
% % % % % legend_spc_vect{1} = '0';
% % % % % for SV = 1:ch
% % % % %     figure()
% % % % %     subplot(2,1,1)
% % % % %     plot(track_results(SV).IP,'b.')
% % % % %     subplot(2,1,2)
% % % % %     plot(track_results(SV).IP,'b.')
% % % % %     for idx = 1:length(settings.dll_correlator_spc_vect)
% % % % %         subplot(2,1,1)
% % % % %         hold on
% % % % %         plot(track_results(SV).IE_extra(idx,:),'r.')
% % % % %         subplot(2,1,2)
% % % % %         hold on 
% % % % %         plot(track_results(SV).IL_extra(idx,:),'r.')
% % % % %         legend_spc_vect{idx+1} = num2str(settings.dll_correlator_spc_vect(idx));
% % % % %     end
% % % % %     subplot(2,1,1)
% % % % %     title('Early')
% % % % %     legend(legend_spc_vect)
% % % % %     ylabel('E Correlation'); grid on
% % % % %     subplot(2,1,2)
% % % % %     title('Late')
% % % % %     legend(legend_spc_vect)
% % % % %     ylabel('L Correlation'); grid on
% % % % %     sgtitle(['SV: ', num2str(track_results(SV).SV)])
% % % % % end

% figure()
% subplot(2,1,1)
% plot(0:20:300*20,track_results(1).rem_code_phase(40000:end),'.')
% title('rem code phase VT')
% subplot(2,1,2)
% plot(0:1:300*20,track_results(1).rem_code_phase(40000-6000:40000),'.')
% title('rem code phase Scalar')
% 
% figure()
% subplot(2,1,1)
% plot(0:20:300*20,track_results(1).rem_carrier_phase(40000:end),'.')
% title("rem carrier phase VT")
% subplot(2,1,2)
% plot(0:1:300*20,track_results(1).rem_carrier_phase(40000-6000:40000),'.')
% title("rem carrier phase Scalar")
% 
% figure()
% subplot(2,1,1)
% plot(0:20:300*20,track_results(1).code_phase_error(40000:end),'.')
% title('code phase error VT')
% subplot(2,1,2)
% plot(0:1:300*20,track_results(1).code_phase_error(40000-6000:40000),'.')
% title('code phase error Scalar')
% 
% figure()
% subplot(2,1,1)
% plot(0:20:300*20,track_results(1).carrier_phase_error(40000:end),'.')
% title("carrier phase error VT")
% subplot(2,1,2)
% plot(0:1:300*20,track_results(1).carrier_phase_error(40000-6000:40000),'.')
% title("carrier phase error Scalar")
% 
% figure()
% subplot(2,1,1)
% plot(0:20:300*20,track_results(1).dopp_freq_error(40000:end),'.')
% title("dopp freq error VT")
% subplot(2,1,2)
% plot(0:1:300*20,track_results(1).dopp_freq_error(40000-6000:40000),'.')
% title("dopp freq error Scalar")

% figure();
% plot(track_results(1).IP,'.')

%% Write to table for Google Earth Pro Plotting

% elapsedTime = (settings.T:settings.T:settings.T_periods*settings.T)';
% outputTable = table(lla_save(:,1),lla_save(:,2),lla_save(:,3),elapsedTime, 'VariableNames',{'Latitude (deg)','Longitude (deg)','Altitude (m)','Elapsed Time (s)'});
% writetable(outputTable, 'testGoogleEarthMRI.csv');



function [X, raim_stat] = getReceiverPos(SVpos,psr)
    % solve least squares position iteritively

    ch = length(psr);
    X = zeros(4,1);

    for index = 1:10
    
        u = zeros(3,ch);
        H = zeros(ch,4);
        psr_est = zeros(ch,1);
    
        for idx = 1:ch
            u(:,idx) = [SVpos(1,idx)-X(1);SVpos(2,idx)-X(2); SVpos(3,idx)-X(3)]/sqrt((SVpos(1,idx)-X(1))^2 + (SVpos(2,idx)-X(2))^2 + (SVpos(3,idx)-X(3))^2);
            H(idx,:) = [(-u(:,idx))' 1];
            psr_est(idx,1) = sqrt((SVpos(1,idx)-X(1))^2 + (SVpos(2,idx)-X(2))^2 + (SVpos(3,idx)-X(3))^2) + X(4);
        end
    
        Z = psr - psr_est;
    
        X = X + pinv(H)*Z;
    
    end
    
    raim_stat = getRaimStat2(H,Z);

end



function raim_stat = getRaimStat2(H,Z)
    W = eye(length(Z))*4;
    P = H/(H'/W*H)*H'/W;
    raim_stat_sq = Z'/W*(eye(length(Z))-P)*Z;
    raim_stat = sqrt(raim_stat_sq);
end
