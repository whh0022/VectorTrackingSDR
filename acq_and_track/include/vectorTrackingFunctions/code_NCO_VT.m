function [E,P,L,track_results] = code_NCO_VT(settings,track_results,idx,epoch)


early_idx = ceil(idx + settings.early_late_spc);
prompt_idx = ceil(idx);
late_idx = ceil(idx - settings.early_late_spc);

early_idx = mod(early_idx-1, settings.Lc) + 1;
prompt_idx = mod(prompt_idx-1, settings.Lc) + 1;
late_idx = mod(late_idx-1, settings.Lc) + 1;

PRN = track_results.PRN;

E = PRN(early_idx);
P = PRN(prompt_idx);
L = PRN(late_idx);

% if epoch == settings.T_periods + 1
    % track_results.rem_code_phase(track_results.epoch_iter+1) = idx(end) + (1/track_results.samples_per_chip) - settings.Lc;
% else
    % track_results.rem_code_phase(track_results.epoch_iter+1) = idx(end) + (1/track_results.samples_per_chip) - settings.Lc*settings.T*1000;
% end

% track_results.rem_code_phase(track_results.epoch_iter+1) = idx(end) + (1/track_results.samples_per_chip) - settings.Lc*settings.T*1000;

% track_results.rem_code_phase(track_results.epoch_iter+1) = prompt_idx(end) + (1/track_results.samples_per_chip) - settings.Lc;
% track_results.rem_code_phase(track_results.epoch_iter+1) = (length(idx)-1)/track_results.samples_per_chip;












% track_results.rem_code_phase(track_results.epoch_iter+1) = idx(end) + (1/track_results.samples_per_chip) - settings.Lc*settings.T*1000;
if epoch == 1
    track_results.rem_code_phase(track_results.epoch_iter+1) = idx(end) + (1/track_results.samples_per_chip) - settings.Lc*(track_results.bitTransition);
    % track_results.rem_code_phase(track_results.epoch_iter+1) = idx(end) + (1/track_results.samples_per_chip) - settings.Lc*0.001*1000;
else
    track_results.rem_code_phase(track_results.epoch_iter+1) = idx(end) + (1/track_results.samples_per_chip) - settings.Lc*settings.T*1000;
end

end