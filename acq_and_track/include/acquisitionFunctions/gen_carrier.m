function carrier = gen_carrier(f_dopp,settings)

    t = (0:settings.num_samples*settings.acq_T_time*1000-1)/settings.fs;

    carrier = exp(-1j*(2*pi*(f_dopp+settings.f_IF)*t));

end