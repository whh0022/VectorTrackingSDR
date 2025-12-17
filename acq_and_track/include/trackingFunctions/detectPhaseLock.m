function [track_results] = detectPhaseLock(settings,track_results)

    dt = 1/settings.fs;

    if mod(track_results.epoch_iter,settings.phase_int_T) == 0

        IP_int(2) = 0;
        QP_int(2) = 0;

        for i = 2:settings.phase_int_T
            j = track_results.epoch_iter-settings.phase_int_T+i;

            IP_int(i+1) = IP_int(i) + (abs(track_results.IP(j)) - IP_int(i-1))*dt;
            QP_int(i+1) = QP_int(i) + (abs(track_results.QP(j)) - QP_int(i-1))*dt;

        end
        track_results.temp_phase_lock = IP_int(end) / QP_int(end);
    end

    track_results.phase_lock(track_results.epoch_iter) = track_results.temp_phase_lock;


end