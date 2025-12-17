function track_results = FLL_PLL_filter(settings,track_results,epoch)
% THIS IS FROM GNSS GREEN BOOK - 3RD ORDER PLL 2ND ORDER FLL

% track_results.acc_sum(epoch+1) = track_results.acc_sum(epoch) + T*((settings.fll_wf0^2)*track_results.dopp_freq_error(epoch+1) + (settings.pll_wp0^3)*track_results.carrier_phase_error(epoch+1));
% track_results.vel_sum(epoch+1) = track_results.vel_sum(epoch)+ T*(0.5*(track_results.acc_sum(epoch+1)+track_results.acc_sum(epoch)) + settings.fll_a2wf0*track_results.dopp_freq_error(epoch+1) + settings.pll_a3wp0_2*track_results.carrier_phase_error(epoch+1));
% 
% track_results.dopp_freq(epoch+1) = 0.5*(track_results.vel_sum(epoch+1)+track_results.vel_sum(epoch)) + settings.pll_b3wp0*track_results.carrier_phase_error(epoch+1);

wf0 = settings.fll_bn/0.53;
a2wf0 = 1.414*wf0;

wp0 = settings.pll_bn/0.7845;
b3wp0 = 2.4*wp0;
a3wp0_2 = 1.1*wp0^2;

T = settings.T;

acc_sum_new = track_results.acc_sum + T*((wf0^2)*track_results.dopp_freq_error(track_results.epoch_iter+1) + (wp0^3)*track_results.carrier_phase_error(track_results.epoch_iter+1));
vel_sum_new = track_results.vel_sum + T*(0.5*(acc_sum_new+track_results.acc_sum) + a2wf0*track_results.dopp_freq_error(track_results.epoch_iter+1) + a3wp0_2*track_results.carrier_phase_error(track_results.epoch_iter+1));
track_results.dopp_freq(track_results.epoch_iter+1) = 0.5*(vel_sum_new+track_results.vel_sum) + b3wp0*track_results.carrier_phase_error(track_results.epoch_iter+1);


track_results.vel_sum = vel_sum_new;
track_results.acc_sum = acc_sum_new;

end