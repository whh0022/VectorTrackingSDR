function [track_results] = get_partial_correlation_VEVL(in_stream,settings,track_results,code_idx,common_sample_number,epoch)

    % ~~~~~ Carrier, Code, Integrate and Dump ~~~~~ %
    [I,Q,track_results] = carrier_NCO_open_v2(in_stream,settings,track_results,epoch);
    % [E,P,L,track_results] = code_NCO_gps_open(settings,track_results,code_idx,epoch);
    [VE,E,P,L,VL,track_results] = code_NCO_open_VEVL(settings,track_results,code_idx,epoch);
    % [track_results,IE,IP,IL,QE,QP,QL] = integrate_and_dump_gps_new(settings,I,Q,E,P,L,track_results,epoch);
    [track_results,VIE,IE,IP,IL,VIL,VQE,QE,QP,QL,VQL] = integrate_and_dump_VEVL(settings,I,Q,VE,E,P,L,VL,track_results,epoch);

    if track_results.half_pred_sample_end <= common_sample_number
        % before or at start
        % all of current IP goes to IP2
        % track_results.IP2 = track_results.IP2 + IP;
        % track_results.QP2 = track_results.QP2 + QP;
        halfPoint = floor(settings.samples_per_code/2);
        % fprintf('Part Correlation I1 -> %i\n',length(I(1:halfPoint)))
        % fprintf('Part Correlation I2 -> %i\n',length(I(halfPoint+1:end)))
        track_results.IP1 = track_results.IP1 + sum(I(1:halfPoint) .* P(1:halfPoint));
        track_results.IP2 = track_results.IP2 + sum(I(halfPoint+1:end) .* P(halfPoint+1:end));
        track_results.QP1 = track_results.QP1 + sum(Q(1:halfPoint) .* P(1:halfPoint));
        track_results.QP2 = track_results.QP2 + sum(Q(halfPoint+1:end) .* P(halfPoint+1:end));
    elseif track_results.half_pred_sample_end >= common_sample_number
        % at end or after
        % all of current IP goes to IP1
        track_results.IP1 = track_results.IP1 + IP;
        track_results.QP1 = track_results.QP1 + QP;
    else
        % inbetween
        % correlate up to halfway point -> IP1
        % the rest goes to IP2
        halfPoint = track_results.pred_sample_end-track_results.half_pred_sample_end;
        % track_results.IP1 = track_results.IP1 + sum(I(1:halfPoint) .* P(1:halfPoint));
        % track_results.IP2 = track_results.IP2 + sum(I(halfPoint+1:end) .* P(halfPoint+1:end));
        % track_results.QP1 = track_results.QP1 + sum(Q(1:halfPoint) .* P(1:halfPoint));
        % track_results.QP2 = track_results.QP2 + sum(Q(halfPoint+1:end) .* P(halfPoint+1:end));
    end

    fprintf('')

    % ~~~~~ Save Temp Results ~~~~~ %
    track_results.VIE_temp = track_results.VIE_temp + VIE;
    track_results.IE_temp = track_results.IE_temp + IE;
    track_results.IP_temp = track_results.IP_temp + IP;
    track_results.IL_temp = track_results.IL_temp + IL;
    track_results.VIL_temp = track_results.VIL_temp + VIL;
    track_results.VQE_temp = track_results.VQE_temp + VQE;
    track_results.QE_temp = track_results.QE_temp + QE;
    track_results.QP_temp = track_results.QP_temp + QP;
    track_results.QL_temp = track_results.QL_temp + QL;
    track_results.VQL_temp = track_results.VQL_temp + VQL;



    if settings.use_extra_dll_correlators

        PRN = track_results.PRN;

        for idx = 1:length(settings.dll_correlator_spc_vect)

            spc = settings.dll_correlator_spc_vect(idx);
    
            E_idx  = ceil(code_idx + spc);
            L_idx  = ceil(code_idx - spc);
        
            E_idx  = mod(E_idx-1, settings.Lc) + 1;
            L_idx  = mod(L_idx-1, settings.Lc) + 1;
        
            E_extra = PRN(E_idx);
            L_extra = PRN(L_idx);
        
            IE_extra = sum(I.*E_extra);
            IL_extra = sum(I.*L_extra);
            QE_extra = sum(Q.*E_extra);
            QL_extra = sum(Q.*L_extra);
        
            % E_tap = sqrt((IE_temp^2)+(QE_temp^2));
            % L_tap = sqrt((IL_temp^2)+(QL_temp^2));
        
            % E_ = E_ + (E_tap)^2;
            % L_ = L_ + (L_tap)^2;
    
            track_results.IE_temp_extra(idx) = track_results.IE_temp_extra(idx) + IE_extra;
            track_results.IL_temp_extra(idx) = track_results.IL_temp_extra(idx) + IL_extra;
            track_results.QE_temp_extra(idx) = track_results.QE_temp_extra(idx) + QE_extra;
            track_results.QL_temp_extra(idx) = track_results.QL_temp_extra(idx) + QL_extra;

        end

        chips_per_code = (length(code_idx)-1)/track_results.samples_per_chip;

        track_results.temp_code_phase = chips_per_code;
        
    end


    if settings.use_cn0_correlators
        % noise taps for cn0
        PRN = track_results.PRN;
    
        for tapIdx = 1:length(settings.tap_vector)
    
            early_idx = ceil(code_idx + settings.tap_vector(tapIdx));
            early_idx = mod(early_idx-1, settings.Lc) + 1;
            E_new  = PRN(early_idx);
        
            late_idx = ceil(code_idx - settings.tap_vector(tapIdx));
            late_idx = mod(late_idx-1, settings.Lc) + 1;
            L_new  = PRN(late_idx);
        
            IE_new = sum(I .* E_new);
            IL_new = sum(I .* L_new);
            QE_new = sum(Q .* E_new);
            QL_new = sum(Q .* L_new);
        
            track_results.IE_noise_temp(tapIdx) = track_results.IE_noise_temp(tapIdx) + IE_new;
            track_results.IL_noise_temp(tapIdx) = track_results.IL_noise_temp(tapIdx) + IL_new;
            track_results.QE_noise_temp(tapIdx) = track_results.QE_noise_temp(tapIdx) + QE_new;
            track_results.QL_noise_temp(tapIdx) = track_results.QL_noise_temp(tapIdx) + QL_new;
        
        end
    end

end