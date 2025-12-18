function settings = init_settings()
% INITIALIZES ALL VARIABLES

%% ---------- File Details ---------- %%
settings.file_type = 2;             % 1 = real : 2 = iq
settings.data_type = 'int16';       % int8 = real : int16 = iq

% settings.file_name = 'C:\Users\whh0022\Documents\Acq_and_Track\Data\gps_gal_march_16_2023_25e6_iq_int16.iq';
% settings.file_name = 'C:\Users\whh0022\Documents\Acq_and_Track\Data\roof_nuc_usrp_2min_5MHz_int16.iq';
% settings.file_name = 'C:\Users\whh0022\Documents\EDGE\starting_06_2025\BaseAndRover4Hendrix\BaseStation.iq';

settings.PRN_codes = load('C:\Users\whh0022\Documents\Acq_and_Track\Data\codes_L1CA.mat');

settings.skip_seconds = 1;


%% ---------- Initilization Parameters ---------- %%
settings.T = 0.001;
settings.T_periods = 40000;
settings.fs = 12.5e6;
settings.fc = 1.023e6;
settings.Lc = 1023;
settings.data_length = 2;
if settings.file_type == 1
    settings.f_IF = 5000445.88565834;
    settings.skip_coeff = 1;
else
    settings.f_IF = 0;
    settings.skip_coeff = 4;
end

settings.f_L1 = 1575.42e6;
settings.c = physconst('LightSpeed');
settings.num_samples = floor(settings.T*settings.fs);
settings.samples_per_chip = settings.fs/settings.fc;
settings.samples_per_code = ceil(settings.samples_per_chip*settings.Lc);
settings.wave_length = settings.c / settings.f_L1;
settings.chip_width = settings.c/settings.fc;
settings.pi = 3.14159265359;

settings.lastSampleNumber = 0;

%% ---------- Acquisition Parameters ---------- %%
settings.load_acq_results = false;
settings.save_acq_results = false;
settings.save_acq_results_name = 'acq_results_bs_40000.mat';   
settings.load_acq_results_name = 'acq_results_bs_40000.mat';
settings.acq_T_time = 0.02;
settings.SV_vect = 1:32;
settings.dop_range = -5e3:50:5e3;
settings.chip_range = 1:settings.num_samples;
settings.acq_threshold = 50;   
settings.plot_acqusition = false;
settings.plot_acq_metric = false;

%% ---------- Tracking Parameters ---------- %%
settings.load_track_results = false;
settings.save_track_results = false;
settings.save_track_results_name = 'track_results_bs_40000.mat'; 
settings.load_track_results_name = 'track_results_bs_40000.mat';
settings.early_late_spc = 0.25;
settings.vearly_vlate_spc = 0.5;

settings.beta = settings.fc/settings.f_L1;

settings.dll_bn = 1;
settings.dll_zeta = 0.707;
settings.dll_a2 = 4*settings.dll_zeta;
settings.dll_wd0 = (4*settings.dll_a2)*settings.dll_bn/(1+settings.dll_a2^2);
settings.dll_a2wd0 = settings.dll_a2*settings.dll_wd0;

settings.fll_bn = 0;
settings.fll_zeta = 0.707;
settings.fll_a2 = 4*settings.fll_zeta;
settings.fll_wf0 = (4*settings.fll_a2)/(1+settings.fll_a2^2)*settings.fll_bn;
settings.fll_a2wf0 = 1.414*settings.fll_wf0;

settings.pll_bn = 15; % 15
settings.pll_wp0 = settings.pll_bn/0.7845;
settings.pll_b3wp0 = 2.4*settings.pll_wp0;
settings.pll_a3wp0_2 = 1.1*settings.pll_wp0^2;

settings.M = 1/tand(15);                    % phase lock threshold = 3.732
settings.phase_int_T = 20;                  % phase lock integration period  

settings.plot_tracking = false;


%% ---------- GPS Navigation Parameters ---------- %%
settings.c = physconst('LightSpeed');

settings.load_nav_results = false;
settings.save_nav_results = false;
settings.save_nav_results_name = 'nav_results_bs.mat';
settings.load_nav_results_name = 'nav_results_bs.mat';

settings.mri_truth_lla = [32.5862788968 -85.494375531376 194.811922722];


























end