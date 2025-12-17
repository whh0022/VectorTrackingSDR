function [newEphem] = getCorrespodingSVs(base,rover)

    for SV = 1:length(base.track_results)
        baseSVs(SV) = base.track_results(SV).SV;
    end

    roverSVs = rover.acq_results.SV;

    iter = 1;

    for SV = 1:length(base.track_results)

        if find(roverSVs==baseSVs(SV))
            
            newEphem(iter) = base.nav_results.ephem(SV);
            iter = iter + 1;

        end

    end


end