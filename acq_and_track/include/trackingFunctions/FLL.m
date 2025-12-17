function track_results = FLL(settings,track_results,I,Q,P,epoch)

IP1 = track_results.IP1;
QP1 = track_results.QP1;
IP2 = track_results.IP2;
QP2 = track_results.QP2;

cross_val = IP1*QP2 - IP2*QP1;
dot_val = IP1*IP2 + QP1*QP2;

track_results.dopp_freq_error(track_results.epoch_iter+1) = atan2(cross_val,dot_val) / (2*pi*(settings.T));

track_results.IP1 = 0;
track_results.QP1 = 0;
track_results.IP2 = 0;
track_results.QP2 = 0;

end