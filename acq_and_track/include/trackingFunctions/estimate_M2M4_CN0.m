function [track_results] = estimate_M2M4_CN0(settings,track_results)

dt = settings.T;
alpha = 1e-2;

if track_results.epoch_iter >= 20

    fprintf('')

    M2      = sum(track_results.IP(track_results.epoch_iter-19:track_results.epoch_iter).^2 + track_results.QP(track_results.epoch_iter-19:track_results.epoch_iter).^2) / 20;
    M4      = sum(track_results.IP(track_results.epoch_iter-19:track_results.epoch_iter).^4 + track_results.QP(track_results.epoch_iter-19:track_results.epoch_iter).^4) / 20;

    track_results.M2_filt = track_results.M2_filt + alpha*(M2 - track_results.M2_filt);
    track_results.M4_filt = track_results.M4_filt + alpha*(M4 - track_results.M4_filt);

    % M4 = M2 ^ 2;
    S = sqrt(2*(track_results.M2_filt^2) - track_results.M4_filt);
    N = abs(track_results.M2_filt - S);
    SNR = S / N;
    track_results.CN0_m2m4(track_results.epoch_iter) = 10*log10(SNR / dt);

else
    fprintf('')
    track_results.M2_filt = track_results.M2_filt + (track_results.IP(track_results.epoch_iter)^2 + track_results.QP(track_results.epoch_iter)^2);
    track_results.M4_filt = track_results.M4_filt + (track_results.IP(track_results.epoch_iter)^4 + track_results.QP(track_results.epoch_iter)^4);
end


end