function [track_results] = estimate_CN0_noise_correlators(settings,code_idx_vect,I,Q,IE_correct,IL_correct,QE_correct,QL_correct,track_results)

% code_idx_vector is in samples

% tap_vector = [50 110 150 225 310 400 495 600 720 805 900 980];

PRN = track_results.PRN;

for tapIdx = 1:length(settings.tap_vector)

    early_idx = ceil(code_idx_vect + settings.tap_vector(tapIdx));
    early_idx = mod(early_idx-1, settings.Lc) + 1;
    E  = PRN(early_idx);

    late_idx = ceil(code_idx_vect - settings.tap_vector(tapIdx));
    late_idx = mod(late_idx-1, settings.Lc) + 1;
    L  = PRN(late_idx);

    IE = sum(I .* E);
    IL = sum(I .* L);
    QE = sum(Q .* E);
    QL = sum(Q .* L);

    IE_noise(tapIdx) = track_results.IE_noise_temp(tapIdx) + IE;
    IL_noise(tapIdx) = track_results.IL_noise_temp(tapIdx) + IL;
    QE_noise(tapIdx) = track_results.QE_noise_temp(tapIdx) + QE;
    QL_noise(tapIdx) = track_results.QL_noise_temp(tapIdx) + QL;

    track_results.IE_noise_temp(tapIdx) = 0;
    track_results.IL_noise_temp(tapIdx) = 0;
    track_results.QE_noise_temp(tapIdx) = 0;
    track_results.QL_noise_temp(tapIdx) = 0;

end




% calculate noise/power variances and estimate cn0
% noise variance
% filtered power
% filtered noise
% mean power
% mean noise
% cn0

alpha = 0;

track_results.signal_power(track_results.epoch_iter) = (IE_correct + IL_correct)^2 + (QE_correct + QL_correct)^2;
track_results.noise_variance(track_results.epoch_iter) = var([IE_noise,IL_noise,QE_noise,QL_noise]);

filtered_power = (1-alpha)*track_results.signal_power(track_results.epoch_iter) + alpha*track_results.mean_power;
filtered_noise = (1-alpha)*track_results.noise_variance(track_results.epoch_iter) + alpha*track_results.mean_noise;

track_results.mean_power = mean(track_results.signal_power(1:track_results.epoch_iter));
track_results.mean_noise = mean(track_results.noise_variance(1:track_results.epoch_iter));

CN0 = (filtered_power - 4*filtered_noise) / (filtered_noise*2*settings.T);
track_results.CN0_dB(track_results.epoch_iter) = real(10*log10(CN0));
track_results.CN0_noise_correlators(track_results.epoch_iter) = 10.^(track_results.CN0_dB(track_results.epoch_iter)./10);

end