function [track_results] = get_full_correlation_VEVL(in_stream,settings,track_results,code_idx,common_sample_number,epoch)

    % ~~~~~ Replicas - Carrier / Code / Integrate and Dump ~~~~~ %
    [I,Q,track_results] = carrier_NCO(in_stream,settings,track_results,epoch);
    [VE,E,P,L,VL,track_results] = code_NCO_VEVL(settings,track_results,code_idx,epoch);
    [track_results,VIE,IE,IP,IL,VIL,VQE,QE,QP,QL,VQL] = integrate_and_dump_VEVL(settings,I,Q,VE,E,P,L,VL,track_results,epoch);

    % if track_results.half_pred_sample_end <= common_sample_number - settings.samples_per_code
    %     % halfway point is before or at start of instream
    %     % all of current IP goes to IP2
    %     track_results.IP2 = track_results.IP2 + IP;
    %     track_results.QP2 = track_results.QP2 + QP;
    % elseif track_results.half_pred_sample_end >= common_sample_number
    %     % halfway point is at end or after instream
    %     % all of current IP goes to IP1
    %     track_results.IP1 = track_results.IP1 + IP;
    %     track_results.QP1 = track_results.QP1 + QP;
    % else
    %     % inbetween
    %     % correlate up to halfway point -> IP1 / the rest goes -> IP2
    %     halfPoint = track_results.pred_sample_end-track_results.half_pred_sample_end;
    %     track_results.IP1 = track_results.IP1 + sum(I(1:halfPoint)     .* P(1:halfPoint));
    %     track_results.IP2 = track_results.IP2 + sum(I(halfPoint+1:end) .* P(halfPoint+1:end));
    %     track_results.QP1 = track_results.QP1 + sum(Q(1:halfPoint)     .* P(1:halfPoint));
    %     track_results.QP2 = track_results.QP2 + sum(Q(halfPoint+1:end) .* P(halfPoint+1:end));
    % end

    if track_results.half_pred_sample_end <= common_sample_number - settings.samples_per_code

        % fprintf('Full Correlation I2 -> %i\n\n',length(in_stream))
        % halfway point is before or at start of instream
        % all of current IP goes to IP2
        track_results.IP2 = track_results.IP2 + IP;
        track_results.QP2 = track_results.QP2 + QP;
    elseif track_results.half_pred_sample_end >= common_sample_number
        % halfway point is at end or after instream
        % all of current IP goes to IP1
        track_results.IP1 = track_results.IP1 + IP;
        track_results.QP1 = track_results.QP1 + QP;
    else
        % inbetween
        % correlate up to halfway point -> IP1 / the rest goes -> IP2
        halfPoint = track_results.pred_sample_end-track_results.half_pred_sample_end;
        track_results.IP1 = track_results.IP1 + sum(I(1:halfPoint)     .* P(1:halfPoint));
        track_results.IP2 = track_results.IP2 + sum(I(halfPoint+1:end) .* P(halfPoint+1:end));
        track_results.QP1 = track_results.QP1 + sum(Q(1:halfPoint)     .* P(1:halfPoint));
        track_results.QP2 = track_results.QP2 + sum(Q(halfPoint+1:end) .* P(halfPoint+1:end));
    end

    % IP_ = track_results.IP1 + track_results.IP2;
    % QP_ = track_results.QP1 + track_results.QP2;

    fprintf('')



    % ~~~~~ Combine Temp results and 2 ~~~~~ %
    track_results.VIE(track_results.epoch_iter) = track_results.VIE_temp + VIE;
    track_results.IE(track_results.epoch_iter)  = track_results.IE_temp  + IE;
    track_results.IP(track_results.epoch_iter)  = track_results.IP_temp  + IP;
    track_results.IL(track_results.epoch_iter)  = track_results.IL_temp  + IL;
    track_results.VIL(track_results.epoch_iter) = track_results.VIL_temp + VIL;
    track_results.VQE(track_results.epoch_iter) = track_results.VQE_temp + VQE;
    track_results.QE(track_results.epoch_iter)  = track_results.QE_temp  + QE;
    track_results.QP(track_results.epoch_iter)  = track_results.QP_temp  + QP;
    track_results.QL(track_results.epoch_iter)  = track_results.QL_temp  + QL;
    track_results.VQL(track_results.epoch_iter) = track_results.VQL_temp + VQL;

    % Set temp correlations results back to zero
    track_results.VIE_temp = 0;
    track_results.IE_temp  = 0;
    track_results.IP_temp  = 0;
    track_results.IL_temp  = 0;
    track_results.VIL_temp = 0;
    track_results.VQE_temp = 0;
    track_results.QE_temp  = 0;
    track_results.QP_temp  = 0;
    track_results.QL_temp  = 0;
    track_results.VQL_temp = 0;

    % ~~~~~ CN0 Estimator ~~~~~ %
    [track_results] = estimateCN0(settings,track_results,epoch);
    % if mod(epoch,5)==0
    % 
    %     I_ = track_results.IP(track_results.epoch_iter-4:track_results.epoch_iter);
    %     Q_ = track_results.QP(track_results.epoch_iter-4:track_results.epoch_iter);
    % 
    %     P = I_.^2 + Q_.^2;
    % 
    %     Pn = var(diff(I_)) + var(diff(Q_));
    % 
    %     M = 50;  % 50 × 20 ms = 1 second
    % 
    %     % P_avg  = movmean(P,  M);
    %     P_avg  = mean(P);
    %     Pn_avg = movmean(Pn, M);
    % 
    %     CN0 = (P_avg - Pn_avg) ./ Pn_avg / settings.T;
    %     CN0_dBHz = real(10*log10(CN0));
    % 
    %     % track
    % 
    % 
    % 
    % end

    % [track_results] = estimate_M2M4_CN0(settings,track_results);

    if settings.use_cn0_correlators
        [track_results] = estimate_CN0_noise_correlators(settings,code_idx,I,Q,track_results.IE(track_results.epoch_iter),track_results.IL(track_results.epoch_iter),track_results.QE(track_results.epoch_iter),track_results.QL(track_results.epoch_iter),track_results);
    end

    if epoch*settings.T >= 0.5
        IP_CN0 = track_results.IP(track_results.epoch_iter-24:track_results.epoch_iter)';
        IL_CN0 = track_results.IL(track_results.epoch_iter-24:track_results.epoch_iter)';
        track_results.CN0_dBHz(track_results.epoch_iter) = estimate_CN0_NWPR(IP_CN0, IL_CN0, settings.T);
    end

    % ~~~~~ Phase Lock Detector ~~~~~ %
    [track_results] = detectPhaseLock(settings,track_results);

    % ~~~~~ Discriminators ~~~~~ %
    track_results = PLL(track_results,epoch);
    track_results = FLL(settings,track_results,I,Q,P,epoch);

    if settings.use_extra_dll_correlators
        track_results = DLL_extra_correlators(settings,track_results,I,Q,code_idx,epoch);
        for idx = 1:length(settings.dll_correlator_spc_vect)
            track_results.IE_temp_extra(idx) = 0;
            track_results.IL_temp_extra(idx) = 0;
            track_results.QE_temp_extra(idx) = 0;
            track_results.QL_temp_extra(idx) = 0;
        end
    else
        % track_results = DLL(track_results,epoch);
        track_results = DLL_VEVL(track_results,epoch);
    end

    % track_results.IP_old = track_results.IP(track_results.epoch_iter);
    % track_results.QP_old = track_results.QP(track_results.epoch_iter);
        
    % ~~~~~ Filters ~~~~~ %
    % if settings.fll_bn > 0
        % track_results = FLL_PLL_filter(settings,track_results,epoch);
        % track_results = DLL_filter(settings,track_results,epoch);
    % else
        % track_results = PLL_2nd_order(settings,track_results,epoch);
        % track_results = DLL_2nd_order(settings,track_results,epoch);
    % end

end