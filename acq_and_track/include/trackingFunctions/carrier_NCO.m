function [I, Q, track_results] = carrier_NCO(in_stream,settings,track_results,epoch)

t = (track_results.code_idx_start-1:track_results.code_idx_end)/settings.fs;

carrier = exp(-1j*(2*pi*(settings.f_IF+track_results.dopp_freq(track_results.epoch_iter))*t + track_results.rem_carrier_phase(track_results.epoch_iter)));

I = real(carrier(1:end-1) .* in_stream);
Q = imag(carrier(1:end-1) .* in_stream);

track_results.rem_carrier_phase(track_results.epoch_iter+1) = rem(t(end)*2*pi*(settings.f_IF+track_results.dopp_freq(track_results.epoch_iter))+track_results.rem_carrier_phase(track_results.epoch_iter), 2*pi);

end