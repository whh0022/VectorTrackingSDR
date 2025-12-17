function [position_time_stats] = calcPositionAndTimeStats(roverNED,truthNED)
% roverNED = [x,3] position vector
% truthNED = [x,3] position vector

roverNEDmag = vecnorm(roverNED,2,2);
truthNEDmag = vecnorm(truthNED,2,2);

twoCounter = 1;
fiveCounter = 1;
tenCounter = 1;
twoVect = NaN;
fiveVect = NaN;
tenVect = NaN;

for k = 1:length(roverNEDmag)

    if abs(truthNEDmag(k)-roverNEDmag(k)) <= 2

        % if k <= length(truthNED)-10
        if mean(abs(roverNEDmag(k+1:end)-truthNEDmag(k+1:end)) <= 2) == 1
            % the next 10 measurements are also w/in 2
            twoVect(twoCounter) = k;
            twoCounter = twoCounter + 1;
            % end
        end



    elseif abs(truthNEDmag(k)-roverNEDmag(k)) <= 5

        % if k <= length(truthNED)-10
        if mean(abs(roverNEDmag(k+1:end)-(truthNEDmag(k+1:end))) <= 5) == 1
            % the next 10 measurements are also w/in 5
            fiveVect(fiveCounter) = k;
            fiveCounter = fiveCounter + 1;
            % end
        end



    elseif abs(truthNEDmag(k)-roverNEDmag(k)) <= 10

        % if k <= length(truthNED)-10
        if mean(abs(roverNEDmag(k+1:end)-(truthNEDmag(k+1:end))) <= 10) == 1
            % the next 10 measurements are also w/in 10
            tenVect(tenCounter) = k;
            tenCounter = tenCounter + 1;
            % end
        end



    end

end

position_time_stats.twoMinTime = min(twoVect)*20/1000;
position_time_stats.fiveMinTime = min(fiveVect)*20/1000;
position_time_stats.tenMinTime = min(tenVect)*20/1000;




%% FOR 2D Position Statistics

roverNEDmag2D = vecnorm(roverNED(:,1:2),2,2);
truthNEDmag2D = vecnorm(truthNED(:,1:2),2,2);

twoCounter = 1;
fiveCounter = 1;
tenCounter = 1;
twoVect = NaN;
fiveVect = NaN;
tenVect = NaN;

for k = 1:length(roverNEDmag2D)

    if abs(truthNEDmag2D(k)-roverNEDmag2D(k)) <= 2

        % if k <= length(truthNED)-10
        if mean(abs(roverNEDmag2D(k+1:end)-truthNEDmag2D(k+1:end)) <= 2) == 1
            % the next 10 measurements are also w/in 2
            twoVect(twoCounter) = k;
            twoCounter = twoCounter + 1;
            % end
        end



    elseif abs(truthNEDmag2D(k)-roverNEDmag2D(k)) <= 5

        % if k <= length(truthNED)-10
        if mean(abs(roverNEDmag2D(k+1:end)-(truthNEDmag2D(k+1:end))) <= 5) == 1
            % the next 10 measurements are also w/in 5
            fiveVect(fiveCounter) = k;
            fiveCounter = fiveCounter + 1;
            % end
        end



    elseif abs(truthNEDmag2D(k)-roverNEDmag2D(k)) <= 10

        % if k <= length(truthNED)-10
        if mean(abs(roverNEDmag2D(k+1:end)-(truthNEDmag2D(k+1:end))) <= 10) == 1
            % the next 10 measurements are also w/in 10
            tenVect(tenCounter) = k;
            tenCounter = tenCounter + 1;
            % end
        end



    end

end

position_time_stats.twoMinTime2D = min(twoVect)*20/1000;
position_time_stats.fiveMinTime2D = min(fiveVect)*20/1000;
position_time_stats.tenMinTime2D = min(tenVect)*20/1000;


end