function track_results = PLL_2nd_order(settings,track_results,epoch)
% THIS IS FROM SOFTWARE RECEIVER ARCHETECTURE

zeta = 0.7;
K = 1;
% Bn = 5*2*pi;
Bn = settings.pll_bn;
wn = Bn / ((1+(4*(zeta^2)))/(8*zeta));

% track_results.dopp_freq_test = track_results.dopp_freq_test + ((2*zeta*wn)/K)*(track_results.carrier_phase_error_test-track_results.carrier_phase_error_test_last) + ((((wn^2)*settings.T)/K)*track_results.carrier_phase_error_test);
% track_results.dopp_freq(track_results.epoch_iter+1) = track_results.dopp_freq_test;

T = 0.001;

track_results.dopp_freq(track_results.epoch_iter+1) = track_results.dopp_freq(track_results.epoch_iter) + ((2*zeta*wn)/K)*(track_results.carrier_phase_error(track_results.epoch_iter+1)-track_results.carrier_phase_error(track_results.epoch_iter)) + ((((wn^2)*T)/K)*track_results.carrier_phase_error(track_results.epoch_iter+1));

% if track_results.SV == 5
%     track_results.dopp_freq(track_results.epoch_iter+1) = 3324.5;
% end


end