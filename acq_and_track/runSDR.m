function [track_results,acq_results,settings] = runSDR(settings)

    fid = fopen(sprintf('%s',settings.file_name));
    fseek(fid,settings.fs*settings.skip_seconds*settings.skip_coeff,'bof');
    
    [in_stream,~] = fread(fid,settings.num_samples*settings.file_type*settings.acq_T_time*1000,settings.data_type);
    in_stream = in_stream';
    
    if settings.file_type == 2
        real_stream = in_stream(1:2:end);
        imag_stream = in_stream(2:2:end);
        in_stream = real_stream + 1j*imag_stream;
    end
    
    % acquisition
    if settings.load_acq_results
        fprintf('Acquisition Results Loaded ... \n\n')
        load("acq_and_track\include\MATFiles\" + convertCharsToStrings(settings.load_acq_results_name));
        if settings.plot_acq_metric
            figure()
            bar(acq_results.peak_metric)
            title('Acquisition Peak Metric'); xlabel("SV's"); ylabel('Peak Metric')
        end
    else
        fprintf('Begin Acquisition ... \n\n')
        acq_results = acquisition(in_stream,settings);
        fprintf('End Acquisition ... \n\n')
    end
    
    
    % initialize acquired channels
    acq_results = init_channels(acq_results,settings);
    
    
    % run scalar tracking
    if settings.load_track_results
        fprintf('Scalar Results Loaded ... \n\n')
        load("acq_and_track\include\MATFiles\" + convertCharsToStrings(settings.load_track_results_name));
        if settings.plot_tracking
            plot_tracking(settings,track_results,length(track_results));
        end
    else
        fprintf('Begin Scalar Tracking ... \n\n')
        [track_results] = tracking_same_int(fid,acq_results,settings);
        fprintf('End Scalar Tracking ... \n\n')
    end

    fclose(fid);

end