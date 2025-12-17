function track_results = DLL_filter(settings,track_results,epoch)
% THIS IS FROM GNSS GREEN BOOK - 2ND ORDER

% track_results.vel_dll_sum(epoch+1) = track_results.vel_dll_sum(epoch) + settings.T*(settings.dll_wd0^2)*track_results.code_phase_error(epoch+1);
% code_dopp = 0.5*(track_results.vel_dll_sum(epoch+1)+track_results.vel_dll_sum(epoch)) + settings.dll_a2wd0*track_results.code_phase_error(epoch+1);
% 
% track_results.code_freq(epoch+1) = settings.fc + code_dopp + (settings.beta)*track_results.dopp_freq(epoch+1);

zeta = 0.7;
a2 = 4*zeta;
wd0 = (4*a2)/(1+a2^2)*settings.dll_bn;
a2wd0 = a2*wd0;

beta = 1.023e6/1575.42e6;

T = settings.T;

vel_dll_sum_new = track_results.vel_dll_sum + T*(wd0^2)*track_results.code_phase_error(track_results.epoch_iter+1);
code_dopp = 0.5*(vel_dll_sum_new+track_results.vel_dll_sum) + a2wd0*track_results.code_phase_error(track_results.epoch_iter+1);
track_results.code_freq(track_results.epoch_iter+1) = 1.023e6 + code_dopp + (beta)*track_results.dopp_freq(track_results.epoch_iter+1);

track_results.vel_dll_sum = vel_dll_sum_new;

end