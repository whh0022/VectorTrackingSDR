function track_results = DLL_2nd_order(settings,track_results,epoch)
% THIS IS FROM SOFTWARE RECEIVER ARCHETECTURE

zeta = settings.dll_zeta;
% zeta = 0.7;
K = 0.25;
% Bn = 0.1; 
Bn = settings.dll_bn;
wn = Bn / ((1+(4*(zeta^2)))/(8*zeta));

T = 0.001;

track_results.code_freq(track_results.epoch_iter+1) =  track_results.code_freq(track_results.epoch_iter) + 2*zeta*wn/K*(track_results.code_phase_error(track_results.epoch_iter+1) - track_results.code_phase_error(track_results.epoch_iter)) + wn^2*T/K*track_results.code_phase_error(track_results.epoch_iter+1);



end