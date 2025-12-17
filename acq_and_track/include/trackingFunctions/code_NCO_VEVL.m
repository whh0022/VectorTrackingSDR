function [VE,E,P,L,VL,track_results] = code_NCO_VEVL(settings,track_results,idx,epoch)


very_early_idx = ceil(idx + settings.vearly_vlate_spc);
early_idx      = ceil(idx + settings.early_late_spc);
prompt_idx     = ceil(idx);
late_idx       = ceil(idx - settings.early_late_spc);
very_late_idx  = ceil(idx - settings.vearly_vlate_spc);

very_early_idx = mod(very_early_idx-1, settings.Lc) + 1;
early_idx      = mod(early_idx-1,      settings.Lc) + 1;
prompt_idx     = mod(prompt_idx-1,     settings.Lc) + 1;
late_idx       = mod(late_idx-1,       settings.Lc) + 1;
very_late_idx  = mod(very_late_idx-1,  settings.Lc) + 1;

PRN = track_results.PRN;

VE = PRN(very_early_idx);
E  = PRN(early_idx);
P  = PRN(prompt_idx);
L  = PRN(late_idx);
VL = PRN(very_late_idx);

if epoch == 1
    track_results.rem_code_phase(track_results.epoch_iter+1) = idx(end) + (1/track_results.samples_per_chip) - settings.Lc*(track_results.bitTransition+1);
else
    track_results.rem_code_phase(track_results.epoch_iter+1) = idx(end) + (1/track_results.samples_per_chip) - settings.Lc*settings.T*1000;
end

end