function track_results = DLL(track_results,epoch)

A1 = sqrt((track_results.IE(track_results.epoch_iter)^2)+(track_results.QE(track_results.epoch_iter)^2));
A2 = sqrt((track_results.IL(track_results.epoch_iter)^2)+(track_results.QL(track_results.epoch_iter)^2));

% track_results.code_phase_error_test_last = track_results.code_phase_error_test;
% track_results.code_phase_error_test = (0.5)*(A1-A2)/(A1+A2);

track_results.code_phase_error(track_results.epoch_iter+1) = (0.5)*(A1-A2)/(A1+A2);

end