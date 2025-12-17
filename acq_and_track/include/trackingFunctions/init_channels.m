function acq_results = init_channels(acq_results,settings)
% INITIALIZES CHANNELS FOR TRACKING

    k = 1;

    while k <= length(acq_results.SV)

        if acq_results.peak_metric(k) < settings.acq_threshold

            acq_results.SV(k) = [];
            acq_results.code_delay(k) = [];
            acq_results.dopp_freq(k) = [];
            acq_results.peak_metric(k) = [];

            k = k - 1;

        end

         k = k + 1;

    end



end