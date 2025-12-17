function [idx] = synchToNavBit(settings,track_results)
% Hendrix Hubbard
% 12/12/2025

ch = length(track_results);

for SV = 1:ch

    bits = track_results(SV).IP(10000:10000+600);
    bits(bits>0) = 1;
    bits(bits<0) = 0;

    % figure()
    % plot(bits)

    bitDiff = diff(bits);

    % figure()
    % plot(bitDiff,'.')

    flip = find(bitDiff);

    flipDiff = diff(flip);

    for i = 1:length(flip)

        if flipDiff(i) == 20
            idx(SV) = mod(flip(i)-2,20);
            break
        end

    end

end



end