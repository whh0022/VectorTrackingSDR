function [track_results,settings] = tracking_same_int(fid,acq_results,settings)
% TRACKING LOOP FOR EACH CHANNEL

track_results = struct( ...
    'SV', 0, ...
    'epoch_iter', 1, ...
    ... % ===== Tracking Variables ===== %
    'dopp_freq',zeros(1,settings.T_periods), ...
    'code_freq',zeros(1,settings.T_periods), ...
    'rem_code_phase', zeros(1,settings.T_periods), ...
    'rem_carrier_phase', zeros(1,settings.T_periods), ...
    'code_phase_error', zeros(1,settings.T_periods), ...
    'carrier_phase_error', zeros(1,settings.T_periods), ...
    'dopp_freq_error', zeros(1,settings.T_periods), ...
    'common_code_phase', zeros(1,settings.T_periods), ...
    ... % ===== Dynamic Vector Variables ===== %
    'pred_sample_end', 0, ...
    'half_pred_sample_end', 0, ...
    'samples_per_chip', 0, ...
    'samples_per_code', 0, ...
    'code_idx', 0, ...
    'epoch_iter_counter', NaN(1,settings.T_periods), ...)
    'chip_count', zeros(1,settings.T_periods), ...
    'ms_count', 0, ...
    'loopClosureAbsoluteSample', zeros(1,settings.T_periods), ...
    'lastCommonSampleNumber', 0, ...
    ... % ===== Correlation Variables ===== %
    'IE_temp', 0, ...
    'IP_temp', 0, ...
    'IL_temp', 0, ...
    'QE_temp', 0, ...
    'QP_temp', 0, ...
    'QL_temp', 0, ...
    'IVE', zeros(1,settings.T_periods), ...
    'IE', zeros(1,settings.T_periods), ...
    'IP', zeros(1,settings.T_periods), ...
    'IL', zeros(1,settings.T_periods), ...
    'IVL', zeros(1,settings.T_periods), ...
    'QVE', zeros(1,settings.T_periods), ...
    'QE', zeros(1,settings.T_periods), ...
    'QP', zeros(1,settings.T_periods), ...
    'QL', zeros(1,settings.T_periods), ...
    'QVL', zeros(1,settings.T_periods), ...
    'IP_old', 0, ...
    'QP_old', 0, ...
    'bits', 0, ...
    'IP1', 0, ...
    'IP2', 0, ...
    'QP1', 0, ...
    'QP2', 0, ...
    'fll_sampleCounter', 0, ...
    ... % ===== Estimators ===== %
    'temp_phase_lock', 0, ...
    'phase_lock', zeros(1,settings.T_periods/settings.phase_int_T), ...
    'CN0', zeros(1,settings.T_periods), ...
    'M2_filt', 0, ...
    'M4_filt', 0, ...
    'CN0_m2m4', zeros(1,settings.T_periods), ...
    'Pc', 0, ...
    'Pn', 0, ...
    'CN0_dBHz', zeros(1,settings.T_periods), ...
    ... % ===== Filters ===== %
    'vel_sum', 0, ...
    'vel_dll_sum', 0, ...
    'acc_sum', 0 ...
    );


track_results = repmat(track_results,length(acq_results.SV),1);

common_sample_number = zeros(1,settings.T_periods);

% Line up data file to skip seconds
fseek(fid,settings.fs*settings.skip_seconds*settings.skip_coeff,'bof');

% Initialize Starting Variables for each SV Channel
for k = 1:length(acq_results.SV)
    track_results(k).SV = acq_results.SV(k);
    track_results(k).dopp_freq(1:2) = acq_results.dopp_freq(k);
    track_results(k).vel_sum = acq_results.dopp_freq(k);
    track_results(k).code_freq(1:2) = settings.fc;
    track_results(k).PRN = settings.PRN_codes.codes_L1CA(:,track_results(k).SV)';
    track_results(k).pred_sample_end = (ftell(fid)/4) + acq_results.code_delay(k);
    track_results(k).idx_start = 1;
    track_results(k).idx_end = acq_results.code_delay(k);
    track_results(k).code_idx_start = (settings.fs/1000 - acq_results.code_delay(k)) + 1;
    track_results(k).code_idx_end = settings.fs/1000;
    track_results(k).samples_per_chip = settings.fs/settings.fc;
    track_results(k).samples_per_code = ceil(track_results(k).samples_per_chip*settings.Lc);
    track_results(k).code_idx = 0 : (1/track_results(k).samples_per_chip) : (track_results(k).samples_per_code-1)/track_results(k).samples_per_chip + track_results(k).rem_code_phase(1);
    % track_results(SV).half_pred_sample_end = base.nav_results.lastAbsLoopSample(SV) + floor(samplesPerCode(SV)/2);
    track_results(k).half_pred_sample_end =  track_results(k).pred_sample_end - floor(track_results(k).samples_per_code/2);
end

% Begin Epoch Loop
for epoch = 1:settings.T_periods

    if mod(epoch,1000) == 0
        fprintf('Epoch: %i\n',epoch)
    end

    % ----- Load In_Stream ----- %
    in_stream = load_in_stream(fid,settings,settings.fs*settings.T);
    common_sample_number(epoch) = ftell(fid)/4; % Sample # to take code phase measurement

    % Loop through each SV Channel
    for SV = 1:length(acq_results.SV)

        % Will loop through in_streams until no more PRN endings are w/in current in_stream
        while track_results(SV).pred_sample_end <= common_sample_number(epoch)

            % ----- Adjust Vector Lengths ----- %
            in_stream_new = in_stream(track_results(SV).idx_start:track_results(SV).idx_end);
            code_idx = track_results(SV).code_idx(track_results(SV).code_idx_start:track_results(SV).code_idx_end);

            % ----- Add old Temp IP Values (if any) and close PRN ----- %
            [track_results(SV)] = get_full_correlation(in_stream_new,settings,track_results(SV),code_idx,common_sample_number(epoch),epoch);
            track_results(SV).loopClosureAbsoluteSample(track_results(SV).epoch_iter) = track_results(SV).pred_sample_end;

            track_results(SV).ms_count = track_results(SV).ms_count + 1;
            if track_results(SV).ms_count > 1
                track_results(SV).chip_count(track_results(SV).epoch_iter) = length(code_idx);
            end

            % ----- Save Bit Values ----- %
            if track_results(SV).IP(track_results(SV).epoch_iter) > 0
                track_results(SV).bits(track_results(SV).epoch_iter) = 1;
            else
                track_results(SV).bits(track_results(SV).epoch_iter) = -1;
            end

            % ----- Estimate next samples_per_code ----- %
            track_results(SV).samples_per_chip = settings.fs/track_results(SV).code_freq(track_results(SV).epoch_iter+1);
            track_results(SV).samples_per_code = ceil((settings.Lc-track_results(SV).rem_code_phase(track_results(SV).epoch_iter+1))*track_results(SV).samples_per_chip);
            track_results(SV).chips_per_sample = (1/track_results(SV).samples_per_chip);

            % ----- Calculate next pred_sample_end and remaining_samples in in_stream ----- %
            track_results(SV).pred_sample_end = track_results(SV).pred_sample_end + track_results(SV).samples_per_code;
            track_results(SV).remaining_samples = settings.fs/1000 - track_results(SV).idx_end;
            track_results(SV).half_pred_sample_end = track_results(SV).pred_sample_end - floor(track_results(SV).samples_per_code/2);

            % ----- Calculate code phase ----- %
            track_results(SV).temp_code_phase = track_results(SV).remaining_samples;

            % ----- Generate New PRN idx Vector ----- %
            track_results(SV).code_idx = track_results(SV).rem_code_phase(track_results(SV).epoch_iter+1) : track_results(SV).chips_per_sample : (track_results(SV).samples_per_code-1)/track_results(SV).samples_per_chip + track_results(SV).rem_code_phase(track_results(SV).epoch_iter+1);

            % ----- Predict where next PRN code end will place w.r.t current instream ----- %
            if track_results(SV).pred_sample_end == common_sample_number(epoch)
                % ----- Next PRN closure is at the exact end of common_sample_number - Will loop back through while loop ----- %
                track_results(SV).idx_start = track_results(SV).idx_end + 1;
                track_results(SV).idx_end = settings.fs/1000;
                track_results(SV).code_idx_start = 1;
                track_results(SV).code_idx_end = track_results(SV).samples_per_code;
            elseif track_results(SV).pred_sample_end < common_sample_number(epoch)
                % ----- Next PRN closure is inside of current in_stream - Will loop back thorugh while loop ----- %
                track_results(SV).idx_start = track_results(SV).idx_end + 1;
                track_results(SV).idx_end = settings.fs/1000 - track_results(SV).idx_start;
                track_results(SV).code_idx_start = 1;
                track_results(SV).code_idx_end = track_results(SV).samples_per_code;
            else
                % ----- Next PRN closure is outside of current in_stream - Will be sent to if statement below ----- %
                track_results(SV).idx_start = track_results(SV).idx_end + 1;
                track_results(SV).idx_end = settings.fs/1000;
                track_results(SV).code_idx_start = 1;
                track_results(SV).code_idx_end = track_results(SV).remaining_samples;
            end

            % PRN closure complete -> iterate
            track_results(SV).epoch_iter = track_results(SV).epoch_iter + 1;
            
        end % End of While Loop

        % ----- Check if there is any in_stream left to be processed (Partial Correlation) ----- %
        if track_results(SV).remaining_samples > 0

            % ----- Adjust Vector Lengths ----- %
            in_stream_new = in_stream(track_results(SV).idx_start:track_results(SV).idx_end);
            code_idx = track_results(SV).code_idx(track_results(SV).code_idx_start:track_results(SV).code_idx_end);

            track_results(SV).fll_sampleCounter = track_results(SV).remaining_samples;

            track_results(SV).temp_code_phase = track_results(SV).remaining_samples;

            % ----- Save Temp IP Values and get Temp Code Phase ----- %
            [track_results(SV)] = get_partial_correlation(in_stream_new,settings,track_results(SV),code_idx,common_sample_number(epoch),epoch);

            track_results(SV).chip_count(track_results(SV).epoch_iter-1) = length(code_idx);

            % ----- Calculate remaining samples in in_stream ----- %
            track_results(SV).remaining_samples = settings.fs/1000 - track_results(SV).idx_end;

            % ----- Adjust Index Values - in_stream just closed BUT PRN DID NOT ----- %
            track_results(SV).idx_start = 1;
            track_results(SV).idx_end = track_results(SV).pred_sample_end - common_sample_number(epoch);
            track_results(SV).code_idx_start = track_results(SV).code_idx_end + 1;
            track_results(SV).code_idx_end = track_results(SV).samples_per_code;

        else
            % ----- PRN finished at end of last in_stream ----- %

            if track_results(SV).pred_sample_end <= common_sample_number(epoch) + settings.fs/1000
                % ----- PRN is at or w/in next in_stream ----- %

                % ----- Adjust Index Values ----- %
                track_results(SV).idx_start = 1;
                track_results(SV).idx_end = track_results(SV).pred_sample_end - common_sample_number(epoch); %
                track_results(SV).code_idx_start = 1;
                track_results(SV).code_idx_end = track_results(SV).pred_sample_end - common_sample_number(epoch); %

            else
                % ----- PRN is after next in_stream ----- %
                % will not have a full correlation on the next epoch

                % ----- Adjust Index Values ----- %
                track_results(SV).idx_start = 1;
                track_results(SV).idx_end = settings.fs/1000; %
                track_results(SV).code_idx_start = 1;
                track_results(SV).code_idx_end = settings.fs/1000; %

                track_results(SV).remaining_samples = settings.fs/1000;

            end

        end

        % ----- Save Code Phase ----- %
        track_results(SV).common_code_phase(epoch) = track_results(SV).temp_code_phase;
        track_results(SV).epoch_iter_counter(epoch) = track_results(SV).epoch_iter-1;

        % ======================================================= %
        % ===== END OF CORRELATION LOOP FOR 1 FULL INSTREAM ===== %
        % ======================================================= %

    end % End of All Channels for 1 Full InStream

end % End of All Epochs in File

for SV = 1:length(track_results)
    track_results(SV).lastCommonSampleNumber = ftell(fid)/4;
    track_results(SV).common_sample_number = common_sample_number;
end

ch = length(track_results);
if settings.plot_tracking
    plot_tracking(settings,track_results,ch);
end

if settings.save_track_results
    save('acq_and_track\include\MATFiles\'+convertCharsToStrings(settings.save_track_results_name), 'track_results', '-mat')
end


end % End of Function














