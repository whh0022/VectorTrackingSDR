function CN0_dBHz = estimate_CN0_NWPR(IP, IL, T)
% ESTIMATE_CN0_NWPR Estimates carrier-to-noise density ratio using 
% Narrow-to-Wideband Power Ratio method for GPS L1 vector tracking
%
% Inputs:
%   IP - Prompt correlator output (complex, can be vector of samples)
%   IL - Late correlator output (complex, can be vector of samples)
%   T  - Coherent integration time in seconds (e.g., 0.001 for 1ms)
%   K  - Number of epochs to average over (optional, default = 20)
%
% Output:
%   CN0_dBHz - Estimated C/N0 in dB-Hz
%
% Example:
%   CN0 = estimate_CN0_NWPR(IP_samples, IL_samples, 0.001, 20);
    
    % Ensure inputs are column vectors
    IP = IP(:);
    IL = IL(:);
    
    % Calculate narrowband power (prompt correlator magnitude squared)
    NBP = abs(IP).^2;
    
    % Calculate wideband power (average of prompt and late)
    % Alternative: WBP = abs(IL).^2 (if you want to use only late)
    WBP = (abs(IP).^2 + abs(IL).^2) / 2;
    
    % Average over K epochs for more stable estimate
    NBP_avg = mean(NBP);
    WBP_avg = mean(WBP);
    
    % Calculate signal power estimate
    Ps = NBP_avg - WBP_avg;
    
    % Calculate noise power estimate
    Pn = WBP_avg;
    
    % Ensure signal power is positive (can be negative in very low SNR)
    if Ps <= 0
        % warning('Negative signal power estimate. C/N0 may be below measurable threshold.');
        CN0_dBHz = -Inf;
        return;
    end
    
    % Calculate C/N0 in dB-Hz
    CN0_linear = Ps / (T * Pn);
    CN0_dBHz = 10 * log10(CN0_linear);
    
end