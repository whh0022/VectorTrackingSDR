function [track_results] = get_partial_correlation(in_stream,settings,track_results,code_idx,common_sample_number,epoch)



    % ~~~~~ Carrier, Code, Integrate and Dump ~~~~~ %
    [I,Q,track_results] = carrier_NCO_open_v2(in_stream,settings,track_results,epoch);
    [E,P,L,track_results] = code_NCO_gps_open(settings,track_results,code_idx,epoch);
    [track_results,IE,IP,IL,QE,QP,QL] = integrate_and_dump_gps_new(settings,I,Q,E,P,L,track_results,epoch);

    if track_results.half_pred_sample_end <= common_sample_number - settings.samples_per_code*(settings.T*1000)
        % before or at start
        % all of current IP goes to IP2
        track_results.IP2 = track_results.IP2 + IP;
        track_results.QP2 = track_results.QP2 + QP;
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
        track_results.IP1 = track_results.IP1 + sum(I(1:halfPoint) .* P(1:halfPoint));
        track_results.IP2 = track_results.IP2 + sum(I(halfPoint+1:end) .* P(halfPoint+1:end));
        track_results.QP1 = track_results.QP1 + sum(Q(1:halfPoint) .* P(1:halfPoint));
        track_results.QP2 = track_results.QP2 + sum(Q(halfPoint+1:end) .* P(halfPoint+1:end));
    end

    % ~~~~~ Save Temp Results ~~~~~ %
    track_results.IE_temp = track_results.IE_temp + IE;
    track_results.IP_temp = track_results.IP_temp + IP;
    track_results.IL_temp = track_results.IL_temp + IL;
    track_results.QE_temp = track_results.QE_temp + QE;
    track_results.QP_temp = track_results.QP_temp + QP;
    track_results.QL_temp = track_results.QL_temp + QL;

end