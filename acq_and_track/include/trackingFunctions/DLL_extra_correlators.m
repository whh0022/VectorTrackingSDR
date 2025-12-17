function track_results = DLL_extra_correlators(settings,track_results,I,Q,code_idx,epoch)

PRN = track_results.PRN;
[E_,L_] = deal(0);

for idx = 1:length(settings.dll_correlator_spc_vect)

    spc = settings.dll_correlator_spc_vect(idx);

    E_idx  = ceil(code_idx + spc);
    L_idx  = ceil(code_idx - spc);

    E_idx  = mod(E_idx-1, settings.Lc) + 1;
    L_idx  = mod(L_idx-1, settings.Lc) + 1;

    E = PRN(E_idx);
    L = PRN(L_idx);

    IE = sum(I.*E) + track_results.IE_temp_extra(idx);
    IL = sum(I.*L) + track_results.IL_temp_extra(idx);
    QE = sum(Q.*E) + track_results.QE_temp_extra(idx);
    QL = sum(Q.*L) + track_results.QL_temp_extra(idx);

    track_results.IE_extra(idx,track_results.epoch_iter) = IE;
    track_results.IL_extra(idx,track_results.epoch_iter) = IL;
    track_results.QE_extra(idx,track_results.epoch_iter) = QE;
    track_results.QL_extra(idx,track_results.epoch_iter) = QL;

    E_tap = sqrt((IE^2)+(QE^2));
    L_tap = sqrt((IL^2)+(QL^2));

    E_ = E_ + (E_tap)^2;
    L_ = L_ + (L_tap)^2;

end

track_results.code_phase_error(track_results.epoch_iter+1) = (sqrt(E_) - sqrt(L_)) / (sqrt(E_) + sqrt(L_));


% very_early_idx = ceil(idx + settings.vearly_vlate_spc);
% early_idx      = ceil(idx + settings.early_late_spc);
% prompt_idx     = ceil(idx);
% late_idx       = ceil(idx - settings.early_late_spc);
% very_late_idx  = ceil(idx - settings.vearly_vlate_spc);
% 
% very_early_idx = mod(very_early_idx-1, settings.Lc) + 1;
% early_idx      = mod(early_idx-1, settings.Lc) + 1;
% prompt_idx     = mod(prompt_idx-1, settings.Lc) + 1;
% late_idx       = mod(late_idx-1, settings.Lc) + 1;
% very_late_idx  = mod(very_late_idx-1, settings.Lc) + 1;
% 
% PRN = track_results.PRN;
% 
% VE = PRN(very_early_idx);
% E  = PRN(early_idx);
% P  = PRN(prompt_idx);
% L  = PRN(late_idx);
% VL = PRN(very_late_idx);
% 
% % sum
% 
% 
% VE = sqrt((track_results.VIE(track_results.epoch_iter))^2 + (track_results.VQE(track_results.epoch_iter))^2);
% E  = sqrt((track_results.IE(track_results.epoch_iter)^2)+(track_results.QE(track_results.epoch_iter)^2));
% L  = sqrt((track_results.IL(track_results.epoch_iter)^2)+(track_results.QL(track_results.epoch_iter)^2));
% VL = sqrt((track_results.VIL(track_results.epoch_iter))^2 + (track_results.VQL(track_results.epoch_iter))^2);
% 
% track_results.code_phase_error(track_results.epoch_iter+1) = (abs(VE) + abs(E) - (abs(VL)+abs(L))) / (abs(VE)+abs(E)+abs(VL)+abs(L));

end