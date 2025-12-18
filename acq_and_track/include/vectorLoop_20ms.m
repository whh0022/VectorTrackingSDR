function [track_results,R,doppler,codeError,dopplerError,common_sample_number,loopClosureSampleNumber] = vectorLoop_20ms(settings,track_results,fid,loopClosureSampleNumber,epoch)

    % ----- Load In_Stream ----- %
    in_stream = load_in_stream(fid,settings,settings.samples_per_code);
    common_sample_number = ftell(fid)/4; % Sample # to take code phase measurement

    % Loop through each SV Channel
    for SV = 1:length(track_results)

        % Will loop through in_streams until no more PRN endings are w/in current in_stream
        while track_results(SV).pred_sample_end <= common_sample_number

            % ----- Adjust Vector Lengths ----- %
            in_stream_new = in_stream(track_results(SV).idx_start:track_results(SV).idx_end);
            code_idx = track_results(SV).code_idx(track_results(SV).code_idx_start:track_results(SV).code_idx_end);

            % ----- Add old Temp IP Values (if any) and close PRN ----- %
            [track_results(SV)] = get_full_correlation_VEVL(in_stream_new,settings,track_results(SV),code_idx,common_sample_number,epoch);
            track_results(SV).loopClosureAbsoluteSample(track_results(SV).epoch_iter) = track_results(SV).pred_sample_end;
             

            % ----- Estimate next samples_per_code ----- %
            track_results(SV).samples_per_chip = settings.fs/track_results(SV).code_freq(track_results(SV).epoch_iter+1);
            track_results(SV).samples_per_code = ceil((settings.Lc*settings.T*1000-track_results(SV).rem_code_phase(track_results(SV).epoch_iter+1))*track_results(SV).samples_per_chip);
            if epoch > 1
                loopClosureSampleNumber(SV) = loopClosureSampleNumber(SV) + track_results(SV).samples_per_code;
            end
            

            % ----- Calculate next pred_sample_end and remaining_samples in in_stream ----- %
            track_results(SV).remaining_samples = common_sample_number - track_results(SV).pred_sample_end;
            track_results(SV).pred_sample_end = track_results(SV).pred_sample_end + track_results(SV).samples_per_code;
            track_results(SV).half_pred_sample_end = track_results(SV).pred_sample_end - floor(track_results(SV).samples_per_code/2);

            % ----- Save code phase ----- %
            track_results(SV).temp_code_phase = track_results(SV).rem_code_phase(track_results(SV).epoch_iter+1);

            % ----- Generate New PRN idx Vector ----- %
            track_results(SV).code_idx = track_results(SV).rem_code_phase(track_results(SV).epoch_iter+1) : (1/track_results(SV).samples_per_chip) : (track_results(SV).samples_per_code-1)/track_results(SV).samples_per_chip + track_results(SV).rem_code_phase(track_results(SV).epoch_iter+1);

            % ----- Predict where next PRN code end will place w.r.t current instream ----- %
            if track_results(SV).pred_sample_end == common_sample_number
                % ----- Next PRN closure is at the exact end of common_sample_number - Will loop back through while loop ----- %
                fprintf('PRN at end of ms ... \n')
                track_results(SV).idx_start = track_results(SV).idx_end + 1;
                track_results(SV).idx_end = settings.fs * settings.T;
                track_results(SV).code_idx_start = 1;
                track_results(SV).code_idx_end = track_results(SV).samples_per_code;
            elseif track_results(SV).pred_sample_end < common_sample_number
                % ----- Next PRN closure is inside of current in_stream - Will loop back thorugh while loop ----- %
                fprintf('Two PRN closures inside a while loop ... \n')
                track_results(SV).idx_start = track_results(SV).idx_end + 1;
                track_results(SV).idx_end = settings.fs*settings.T - track_results(SV).idx_start;
                track_results(SV).code_idx_start = 1;
                track_results(SV).code_idx_end = track_results(SV).samples_per_code;
            else
                % ----- Next PRN closure is outside of current in_stream - Will be sent to if statement below ----- %
                track_results(SV).idx_start = track_results(SV).idx_end + 1;
                track_results(SV).idx_end = settings.fs * settings.T;
                track_results(SV).code_idx_start = 1;
                track_results(SV).code_idx_end = track_results(SV).remaining_samples;
            end

            % PRN closure complete -> iterate
            track_results(SV).epoch_iter = track_results(SV).epoch_iter + 1;

        end % End While Loop

        % ----- Check if there is any in_stream left to be processed (Partial Correlation) ----- %
        if track_results(SV).remaining_samples > 0

            % ----- Adjust Vector Lengths ----- %
            in_stream_new = in_stream(track_results(SV).idx_start:track_results(SV).idx_end);
            code_idx = track_results(SV).code_idx(track_results(SV).code_idx_start:track_results(SV).code_idx_end);

            % track_results.half_length = length(in_stream_new);
            % fprintf('half correlation: %i \n', track_results.half_length)

            % ----- Save Temp IP Values ----- %
            [track_results(SV)] = get_partial_correlation_VEVL(in_stream_new,settings,track_results(SV),code_idx,common_sample_number,epoch);

            track_results(SV).remaining_samples = settings.fs*settings.T - track_results(SV).idx_end;

            % ----- Adjust Index Values - in_stream just closed BUT PRN DID NOT ----- %
            track_results(SV).idx_start = 1;
            track_results(SV).idx_end = track_results(SV).pred_sample_end - common_sample_number;
            track_results(SV).code_idx_start = track_results(SV).code_idx_end + 1;
            track_results(SV).code_idx_end = track_results(SV).samples_per_code;

            if track_results(SV).pred_sample_end > common_sample_number + settings.fs*settings.T
                % ----- PRN is after next in_stream ----- %
                fprintf('Skipping over an in_stream ...\n')
                track_results(SV).idx_start = 1;
                track_results(SV).idx_end = settings.fs*settings.T;
                track_results(SV).code_idx_start = 1;
                track_results(SV).code_idx_end = settings.fs*settings.T; %
            end

        elseif track_results(SV).pred_sample_end == common_sample_number + settings.fs*settings.T
            % ----- PRN is exactly at end of next in_stream ----- %
            fprintf('PRN is exacly at end of next in_stream ... \n')
            track_results(SV).idx_start = 1;
            track_results(SV).idx_end = settings.fs*settings.T;
            track_results(SV).code_idx_start = 1;
            track_results(SV).code_idx_end = settings.fs*settings.T; %
        else
            % ----- PRN finished at end of last in_stream ----- %
            track_results(SV).idx_start = 1;
            track_results(SV).idx_end = track_results(SV).pred_sample_end - common_sample_number;
            track_results(SV).code_idx_start = 1;
            track_results(SV).code_idx_end = track_results(SV).pred_sample_end - common_sample_number;
        end

        % save out code phase for pseudoranges: temp code phase will be what ever happened last -> partial or full correlation
        track_results(SV).common_code_phase(epoch) = mod(track_results(SV).temp_code_phase,settings.Lc*settings.T*1000);

        if epoch > 1
            CNO_dB = real(10*log10(track_results(SV).CN0(track_results(SV).epoch_iter-1)));
            CNO_new(SV) = 10.^(CNO_dB./10);
            % CNO_new(SV) = track_results(SV).CN0(track_results(SV).epoch_iter-1);

            % CNO_dB = real(10*log10(track_results(SV).CN0_m2m4(track_results(SV).epoch_iter-1)));
            % CNO_new(SV) = 10.^(CNO_dB./10);
            % CNO_new(SV) = track_results(SV).CN0_m2m4(track_results(SV).epoch_iter-1);
        else
            CNO_new(SV) = 1;
        end

        % CNO_new(SV) = track_results(SV).CN0_m2m4(track_results(SV).epoch_iter-1);

        % CNO_new(SV) = 10.^(track_results(SV).CN0_dB(track_results(SV).epoch_iter-1)./10);
        
    end % End SV

    % save out values for ease in main script
    [codePhase, doppler, codeError, dopplerError] = deal(zeros(length(track_results),1));
    for SV = 1:length(track_results)
        codePhase(SV) = track_results(SV).common_code_phase(epoch)*settings.samples_per_chip/settings.fs;
        doppler(SV) = track_results(SV).dopp_freq(track_results(SV).epoch_iter);
        codeError(SV) = track_results(SV).code_phase_error(track_results(SV).epoch_iter);
        dopplerError(SV) = track_results(SV).dopp_freq_error(track_results(SV).epoch_iter);
        % loopClosureSampleNumber(SV) = track_results(SV).loopClosureAbsoluteSample(track_results(SV).epoch_iter-1);
        % loopClosureSampleNumber(SV) = track_results(SV).loopClosureAbsoluteSample(track_results(SV).epoch_iter-1);
    end

    T = settings.T;
    vR = (settings.chip_width^2)*((1./(2*(T^2).*(CNO_new.^2))) + (1./(4*T.*CNO_new)));
    % vRR = (100^2)*((settings.wave_length/(2*settings.pi))^2)*((2./((T^2).*(CNO_new.^2))) + (2./(T.*CNO_new)));
    vRR = (100^2)*(settings.wave_length/(settings.pi*T))*((2./(T^2.*(CNO_new.^2)))+(2./(T.*CNO_new)));

    % vR = (1./(T*CNO_new)) .* ((1./(2*T*CNO_new))+1);
    % vRR = (8/T^2) .* (1./(T*CNO_new)) .* ((1./(T.*CNO_new))+0.5);

    if epoch == 1
        R = diag([ones(length(vR),1); ones(length(vRR),1)]);
    else
        R = diag([vR'; vRR']);
    end

    % R = 0;
    % doppler = 0;
    % codeError = 0;
    % dopplerError = 0;
    
end % End Function (one integration period)