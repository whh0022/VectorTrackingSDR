function track_results = DLL_VEVL(track_results,epoch)

VE = sqrt((track_results.VIE(track_results.epoch_iter))^2 + (track_results.VQE(track_results.epoch_iter))^2);
E  = sqrt((track_results.IE(track_results.epoch_iter)^2)+(track_results.QE(track_results.epoch_iter)^2));
L  = sqrt((track_results.IL(track_results.epoch_iter)^2)+(track_results.QL(track_results.epoch_iter)^2));
VL = sqrt((track_results.VIL(track_results.epoch_iter))^2 + (track_results.VQL(track_results.epoch_iter))^2);

track_results.code_phase_error(track_results.epoch_iter+1) = (abs(VE) + abs(E) - (abs(VL)+abs(L))) / (abs(VE)+abs(E)+abs(VL)+abs(L));

end