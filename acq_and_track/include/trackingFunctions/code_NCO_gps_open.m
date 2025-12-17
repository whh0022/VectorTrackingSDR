function [E,P,L,track_results] = code_NCO_gps_open(settings,track_results,idx,epoch)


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

% samples_per_chip = settings.fs/settings.fc;
% chips_per_code = length(idx) / samples_per_chip;
% chips_per_code = track_results.chips_per_code_iter;

chips_per_code = (length(idx)-1)/track_results.samples_per_chip;

% track_results.temp_code_phase = idx(end) + (1/samples_per_chip) - chips_per_code;

track_results.temp_code_phase = chips_per_code;

% track_results.open_code_phase = idx(end) + (1/samples_per_chip);

% track_results.temp_code_phase = idx(end) + (1/track_results.samples_per_chip) - settings.Lc;

end