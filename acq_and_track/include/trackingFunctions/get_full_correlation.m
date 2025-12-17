function [track_results] = get_full_correlation(in_stream,settings,track_results,code_idx,common_sample_number,epoch)


    % ~~~~~ Carrier / Code / Integrate and Dump ~~~~~ %
    [I,Q,track_results] = carrier_NCO(in_stream,settings,track_results,epoch);
    [E,P,L,track_results] = code_NCO_gps(settings,track_results,code_idx,epoch);
    [track_results,IE,IP,IL,QE,QP,QL] = integrate_and_dump_gps_new(settings,I,Q,E,P,L,track_results,epoch);

    if track_results.half_pred_sample_end <= common_sample_number - settings.samples_per_code*(settings.T*1000)
        % halfway mark is before or at start of common_sample_number
        % all of current IP goes to IP2
        track_results.IP2 = track_results.IP2 + IP;
        track_results.QP2 = track_results.QP2 + QP;
    elseif track_results.half_pred_sample_end >= common_sample_number
        % halfway mark is at end of common_sample_number or after
        % all of current IP goes to IP1
        track_results.IP1 = track_results.IP1 + IP;
        track_results.QP1 = track_results.QP1 + QP;
    else
        % halfway mark is within the current in stream
        % correlate up to halfway point -> IP1
        % the rest goes to IP2
        halfPoint = track_results.pred_sample_end-track_results.half_pred_sample_end;
        track_results.IP1 = track_results.IP1 + sum(I(1:halfPoint) .* P(1:halfPoint));
        track_results.IP2 = track_results.IP2 + sum(I(halfPoint+1:end) .* P(halfPoint+1:end));
        track_results.QP1 = track_results.QP1 + sum(Q(1:halfPoint) .* P(1:halfPoint));
        track_results.QP2 = track_results.QP2 + sum(Q(halfPoint+1:end) .* P(halfPoint+1:end));
    end


    % ~~~~~ Combine Temp results and 2 ~~~~~ %
    track_results.IE(track_results.epoch_iter) = track_results.IE_temp + IE;
    track_results.IP(track_results.epoch_iter) = track_results.IP_temp + IP;
    track_results.IL(track_results.epoch_iter) = track_results.IL_temp + IL;
    track_results.QE(track_results.epoch_iter) = track_results.QE_temp + QE;
    track_results.QP(track_results.epoch_iter) = track_results.QP_temp + QP;
    track_results.QL(track_results.epoch_iter) = track_results.QL_temp + QL;

    % Set temp correlations results back to zero
    [track_results.IE_temp,track_results.IP_temp,track_results.IL_temp,track_results.QE_temp,track_results.QP_temp,track_results.QL_temp] = deal(0);

    % ~~~~~ CN0 Estimator ~~~~~ %
    [track_results] = estimateCN0(settings,track_results,epoch);

    % if epoch*settings.T >= 0.02
        % IP_CN0 = track_results.IP(track_results.epoch_iter-9:track_results.epoch_iter)';
        % IL_CN0 = track_results.IL(track_results.epoch_iter-19:track_results.epoch_iter)';
        % track_results.CN0_dBHz(track_results.epoch_iter) = estimate_CN0_NWPR(IP_CN0, IL_CN0, settings.T);

        % track_results.CN0_dBHz(track_results.epoch_iter) = estimate_CN0_M2M4(IP_CN0, settings.T, 10);
    % end

    % ~~~~~ Phase Lock Detector ~~~~~ %
    dt = 1/settings.fs;

    if mod(track_results.epoch_iter,settings.phase_int_T) == 0

        IP_int(2) = 0;
        QP_int(2) = 0;

        for i = 2:settings.phase_int_T
            j = track_results.epoch_iter-settings.phase_int_T+i;

            IP_int(i+1) = IP_int(i) + (abs(track_results.IP(j)) - IP_int(i-1))*dt;
            QP_int(i+1) = QP_int(i) + (abs(track_results.QP(j)) - QP_int(i-1))*dt;

        end
        track_results.temp_phase_lock = IP_int(end) / QP_int(end);
    end

    track_results.phase_lock(track_results.epoch_iter) = track_results.temp_phase_lock;


    % ~~~~~ Discriminators ~~~~~ %
    track_results = PLL(track_results,epoch);
    track_results = FLL(settings,track_results,I,Q,P,epoch);
    track_results = DLL(track_results,epoch);

    track_results.IP_old = track_results.IP(track_results.epoch_iter);
    track_results.QP_old = track_results.QP(track_results.epoch_iter);
        
    % ~~~~~ Filters ~~~~~ %
    % if settings.fll_bn > 0
        track_results = FLL_PLL_filter(settings,track_results,epoch);
        track_results = DLL_filter(settings,track_results,epoch);
    % else
        % track_results = PLL_2nd_order(settings,track_results,epoch);
        % track_results = DLL_2nd_order(settings,track_results,epoch);
    % end

end