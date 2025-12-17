function CN0_dBHz = estimate_CN0_M2M4(IP, T, K, Pd)
% ESTIMATE_CN0_M2M4 Estimates carrier-to-noise density ratio using 
% the second and fourth moment (M2M4) method for GPS L1 receivers
%
% The M2M4 method is particularly robust and insensitive to data bit
% transitions, making it ideal for vector tracking receivers.
%
% Inputs:
%   IP - Prompt correlator output (complex, can be vector of samples)
%   T  - Coherent integration time in seconds (e.g., 0.001 for 1ms)
%   K  - Number of epochs to average over (optional, default = 10)
%   Pd - Probability of data bit transition (optional, default = 0.5)
%
% Output:
%   CN0_dBHz - Estimated C/N0 in dB-Hz
%
% Reference: This method is based on the normalized second and fourth
% moments of the prompt correlator magnitude.
%
% Example:
%   CN0 = estimate_CN0_M2M4(IP_samples, 0.001, 10);

    % Set default parameters if not provided
    if nargin < 3 || isempty(K)
        K = 10;
    end
    if nargin < 4 || isempty(Pd)
        Pd = 0.01;  % Assume 50% probability of bit transition
    end
    
    % Ensure input is column vector
    IP = IP(:);
    
    % Check if we have enough samples
    if length(IP) < K
        warning('Not enough samples for requested averaging. Using all available samples.');
        K = length(IP);
    end
    
    % Use K samples
    IP_subset = IP(1:K);
    
    % Calculate the magnitude squared (power) of prompt correlator
    P = abs(IP_subset).^2;
    
    % Calculate second moment (M2) - mean of power
    M2 = mean(P);
    
    % Calculate fourth moment (M4) - mean of power squared
    M4 = mean(P.^2);
    
    % Calculate normalized moment ratio
    % For complex baseband signals: M4/M2^2 = 2 for pure noise, 
    % and approaches 1 for high SNR
    M = M4 / (M2^2);
    
    % Check validity of moment ratio
    if M < 1 || M > 2
        warning('Moment ratio outside valid range [1,2]. M = %.3f. Result may be unreliable.', M);
    end
    
    % Calculate SNR from moment ratio
    % Theoretical relationship: M = (SNR + 1)^2 / (SNR^2 + 2*SNR)
    % Solving for SNR:
    if M <= 1.001  % Very high SNR case
        SNR = 1000;  % Saturate at very high value
    elseif M >= 1.999  % Very low SNR case
        warning('C/N0 estimate near noise floor. Result may be unreliable.');
        SNR = 0.001;
    else
        % Solve quadratic equation: M*SNR^2 + 2*M*SNR - SNR^2 - 2*SNR - 1 = 0
        % Simplified: (M-1)*SNR^2 + 2*(M-1)*SNR - 1 = 0
        a = M - 1;
        b = 2 * (M - 1);
        c = -1;
        
        % Use quadratic formula (take positive root)
        discriminant = b^2 - 4*a*c;
        if discriminant < 0
            warning('Invalid discriminant in SNR calculation.');
            CN0_dBHz = NaN;
            return;
        end
        SNR = (-b + sqrt(discriminant)) / (2*a);
    end
    
    % Ensure SNR is positive
    if SNR <= 0
        warning('Negative or zero SNR estimate.');
        CN0_dBHz = -Inf;
        return;
    end
    
    % Convert SNR to C/N0
    % C/N0 = SNR / T (accounting for integration time)
    CN0_linear = SNR / T;
    CN0_dBHz = 10 * log10(CN0_linear);
    
end