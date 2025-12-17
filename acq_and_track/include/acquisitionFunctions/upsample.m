function upsampled_PRN = upsample(PRN, settings)

    code_phase_step = settings.fc/settings.fs;

    idx = ceil((1:settings.num_samples)*code_phase_step);

    upsampled_PRN = PRN(idx);

    % upsampled_PRN = repmat(upsampled_PRN,1,T*1000/4);
    upsampled_PRN = repmat(upsampled_PRN,1,settings.acq_T_time*1000);

end