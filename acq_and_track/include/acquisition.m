function acq_results = acquisition(in_stream,settings)
% ACQUISITION PROCESS

iter = 1;

acq_results.code_delay = zeros(1,length(settings.SV_vect));
acq_results.dopp_freq = zeros(1,length(settings.SV_vect));




fprintf('[')

for SV = settings.SV_vect

    corr = zeros(length(settings.dop_range),length(settings.chip_range)*settings.acq_T_time*1000);
    corr_total = zeros(length(settings.dop_range),length(settings.chip_range));
    

    acq_results.SV(iter) = SV;

    % if settings.constellation == 1
    PRN = settings.PRN_codes.codes_L1CA(:,SV)';
    % elseif settings.constellation == 2
    %     PRN = settings.PRN_codes_C.codes_E1C(:,SV)';
    % end

    PRN_upsample = upsample(PRN,settings);

    % if settings.constellation == 2
    %     subcarrier = gen_subcarrier_acq(settings);
    %     PRN_upsample = PRN_upsample .* subcarrier;
    % end

    PRN_upsampled = conj(fft(PRN_upsample));

    for dopp_idx = 1:length(settings.dop_range)

        carrier = gen_carrier(settings.dop_range(dopp_idx), settings);

        X_carr_code = fft(in_stream.*carrier) .* PRN_upsampled;

        corr(dopp_idx,:) = abs(ifft(X_carr_code)).^2;

    end

    start = 1;
    finish = settings.fs/1000;
    
    for i = 1:settings.acq_T_time*1000
        corr_total = corr_total+ corr(:,(start:finish));
        start = start + settings.fs/1000;
        finish = finish + settings.fs/1000;
    end

    max_corr = max(max(corr_total));
    [f_dopp,acq_results.code_delay(iter)] = find(corr_total==max_corr);
    
    noise_corr = corr_total;
    noise_corr(f_dopp,:) = zeros(1,length(settings.chip_range));
    noise_corr(:,acq_results.code_delay(iter)) = zeros(1,length(settings.dop_range));
    mean_noise_floor = mean(noise_corr,'all');
    acq_results.peak_metric(iter) = max_corr/mean_noise_floor;

    acq_results.dopp_freq(iter) = settings.dop_range(f_dopp);
     
    if acq_results.peak_metric(iter) > settings.acq_threshold
        fprintf(' %i ',SV)
    else
        fprintf(' . ')
    end
    
    
    if (settings.plot_acqusition == 1) && (acq_results.peak_metric(SV) > settings.acq_threshold)
        figure()
        [X, Y] = meshgrid(settings.chip_range,settings.dop_range);
        surf(X,Y,corr_total,'EdgeColor','none')
        title(['SV: ', num2str(SV)]); 
        xlabel('Delay (samples)'); ylabel('Doppler (Hz)'); zlabel('Correlation')
        colormap parula
    end

%     figure()
%     plot(corr(f_dopp,:))


%     fprintf('SV #: %i\n',SV)
%     fprintf('Code Delay: %i\n',acq_results.code_delay(iter))
%     fprintf('Doppler Frequency: %i\n\n',acq_results.dopp_freq(iter))

    iter = iter + 1;

end

fprintf(']\n')

if settings.plot_acq_metric
    figure()
    bar(acq_results.peak_metric)
    title('Acquisition Peak Metric')
    xlabel("SV's"); ylabel('Peak Metric')

end

if settings.save_acq_results
    save('acq_and_track\include\MATFiles\'+convertCharsToStrings(settings.save_acq_results_name), 'acq_results', '-mat')
end

end