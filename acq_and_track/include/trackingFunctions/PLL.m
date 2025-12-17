function track_results = PLL(track_results,epoch)

% track_results.carrier_phase_error_test_last = track_results.carrier_phase_error_test;

% track_results.carrier_phase_error_test = atan(track_results.QP(track_results.epoch_iter)/track_results.IP(track_results.epoch_iter))/(2*pi);

IP = track_results.IP(track_results.epoch_iter);
QP = track_results.QP(track_results.epoch_iter);

track_results.carrier_phase_error(track_results.epoch_iter+1) = atan(QP/IP)/(2*pi);
% track_results.carrier_phase_error(track_results.epoch_iter+1) = IP*QP;

end