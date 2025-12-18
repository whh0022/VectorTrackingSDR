function [track_results] = estimateCN0(settings,track_results,epoch)

% if epoch == 8
%     fprintf('')
% end

    % alpha = 5e-5;
    alpha = 1e-3;
    % CN0 = 10^(40/10);
    dt = settings.T;
    % dt = 0.001;
    % tmp = 1.0 ./ (CN0 .* dt);
    % dll_var = tmp .* (0.25 + 0.5 .* tmp);
    % pll_var = 0.5*tmp .* (1.0 + 0.5*tmp);
    % fll_var = (1.0 ./ (pi .* dt)).^2 .* tmp .* 2.0 .* (1.0 + tmp);
    
    if epoch > 1
        A_new = track_results.IP(track_results.epoch_iter)^2 + track_results.QP(track_results.epoch_iter)^2;
        A_old = track_results.IP(track_results.epoch_iter-1)^2 + track_results.QP(track_results.epoch_iter-1)^2;

        Pc_old = track_results.Pc;
        Pc = Pc_old + alpha*(0.5*(A_new + A_old) - Pc_old);
        track_results.Pc = Pc;

        Pn_old = track_results.Pn;
        Pn = Pn_old + alpha*((sqrt(A_new) - sqrt(A_old))^2 - Pn_old);
        track_results.Pn = Pn;

        CN0_mag = Pc / (Pn*dt);
        track_results.CN0(track_results.epoch_iter) = 10*log10(CN0_mag);



    
        % Squared SNR Var Estimator
        % PD = track_results.IP(track_results.epoch_iter)^2;
        % Ptot = track_results.IP(track_results.epoch_iter)^2 + track_results.QP(track_results.epoch_iter)^2;
        % PN = Ptot - PD;
        % SNR = PD / PN;
        % track_results.CN0_ssnrv(track_results.epoch_iter) = 10*log10(SNR / dt);
    
        % % M2M4
        % M2      = track_results.IP(track_results.epoch_iter)^2 + track_results.QP(track_results.epoch_iter)^2;
        % M2_filt = track_results.M2_filt;
        % M4      = track_results.IP(track_results.epoch_iter)^4 + track_results.QP(track_results.epoch_iter)^4;
        % M4_filt = track_results.M4_filt;
        % 
        % M2_filt = M2_filt + alpha*(M2 - M2_filt);
        % M4_filt = M4_filt + alpha*(M4 - M4_filt);
        % % M4 = M2 ^ 2;
        % S = sqrt(2*(M2_filt^2) - M4_filt);
        % N = abs(M2_filt - S);
        % SNR = S / N;
        % track_results.CN0_m2m4(track_results.epoch_iter) = 10*log10(SNR / dt);
        % 
        % track_results.M2_filt = M2_filt;
        % track_results.M4_filt = M4_filt;

        % M2M4
        alpha = 1e-3;
        dt = settings.T;
        M2      = track_results.IP(track_results.epoch_iter)^2 + track_results.QP(track_results.epoch_iter)^2;
        M2_filt = track_results.M2_filt;
        M4      = track_results.IP(track_results.epoch_iter)^4 + track_results.QP(track_results.epoch_iter)^4;
        M4_filt = track_results.M4_filt;

        M2_filt = M2_filt + alpha*(M2 - M2_filt);
        M4_filt = M4_filt + alpha*(M4 - M4_filt);
        % M4 = M2 ^ 2;
        S = sqrt(2*(M2_filt^2) - M4_filt);
        N = abs(M2_filt - S);
        SNR = S / N;
        track_results.CN0_m2m4(track_results.epoch_iter) = real(10*log10(SNR / dt));

        track_results.M2_filt = M2_filt;
        track_results.M4_filt = M4_filt;
        
    else
        track_results.M2_filt = (track_results.IP(track_results.epoch_iter)*settings.T*1000)^2 + (track_results.QP(track_results.epoch_iter)*settings.T*1000)^2;
        track_results.M4_filt = (track_results.IP(track_results.epoch_iter)*settings.T*1000)^4 + (track_results.QP(track_results.epoch_iter)*settings.T*1000)^4;
    end

end