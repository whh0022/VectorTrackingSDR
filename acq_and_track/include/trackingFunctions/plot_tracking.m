function [] = plot_tracking(settings,track_results,ch)



for iter = 1:ch

    figure()
    subplot(3,2,1:2)
    plot(track_results(iter).IP,'.')
    hold on
    plot(track_results(iter).QP,'.')
    title('IP and QP')
    ylabel('Correlation')
    % legend('IP','QP')
    xlabel(['Integration Periods: T =  ', num2str(settings.T)])


    % subplot(3,2,2)
    % plot(track_results(iter).rem_code_phase)
    % title('Rem Code Phase')
    % ylabel('Rem Code Phase')

    subplot(3,2,3)
    plot(track_results(iter).dopp_freq,'.')
    title('Doppler Frequency')
    ylabel('[Hz]')

    subplot(3,2,4)
    plot(track_results(iter).code_freq)
    title('Code Frequency')
    ylabel('[Hz]')

    subplot(3,2,5)
    plot(nonzeros(track_results(iter).CN0))
    hold on
    plot(track_results(iter).CN0_m2m4)
    % hold on
    % plot(nonzeros(track_results(iter).CN0_m2m4))
    % plot(track_results(iter).CN0_noise_correlators,'.')
    title('CN0 Estimate')
    ylabel('CN0 (dB-Hz)')
    legend('original','m2m4')
    % plot(track_results(iter).common_code_phase,'.')
    % title('Common Code Phase')
    % ylabel('CN0 (dB-Hz)')
    xlabel(['Integration Periods: T =  ', num2str(settings.T)])

    
    % subplot(3,2,4)
    % plot(track_results(iter).rem_carrier_phase*180/pi)
    % title('Rem Carrier Phase')
    % ylabel('[Degrees]')

    subplot(3,2,6)
    plot(track_results(iter).dopp_freq_error,'.')
    title('dopp freq error')
    % plot(track_results(iter).phase_lock)
    % title('Phase Lock')
    % ylabel('[Metric]')
    % xlabel(['Integration Periods: T =  ', num2str(settings.T)])

    % subplot(3,2,6)
    % plot(track_results(iter).rem_code_phase,'.')
    % plot(track_results(iter).CN0_dB,'.')
    % plot(nonzeros(track_results(iter).CN0_dBHz))
    % title('CN0 Estimate')
    % ylabel('CN0 (dB-Hz)')
    % plot(track_results(iter).phase_lock)
    % title('Phase Lock')
    % ylabel('[Metric]')
        % plot(track_results(iter).rem_code_phase(2:end),'.')
        % title('Rem Code Phase')
        % ylabel('[Metric]')
    % plot(track_results(iter).common_code_phase,'.')
    % title('Common Code Phase')
    % ylabel('Chips')
    % plot(track_results(iter).delta_sample,'.')
    % title('Delta Sample')
    % ylabel('Samples')
    % xlabel(['Integration Periods: T =  ', num2str(settings.T)])

    % subplot(3,2,5)
    % plot(track_results(iter).carrier_phase_error)
    % xlabel(['Integration Periods: T =  ', num2str(settings.T)])
    % title('Carrier Phase Error')
    % ylabel('[cycles]')
    % 
    % subplot(3,2,6)
    % plot(track_results(iter).code_phase_error)
    % title('Code Phase Error')
    % ylabel('[chips]')
    % xlabel(['Integration Periods: T =  ', num2str(settings.T)])

    sgtitle(['SV: ', num2str(track_results(iter).SV)])

    

    TileFigures([],[],[],[],3)
    


end

end