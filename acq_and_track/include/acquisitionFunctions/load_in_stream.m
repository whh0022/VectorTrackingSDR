function in_stream = load_in_stream(fid,settings,samples_per_code)
% LOADS IN DATA FOR TRACKING LOOP EPOCH


[in_stream,~] = fread(fid,samples_per_code*settings.file_type,settings.data_type);
in_stream = in_stream';

if settings.file_type == 2
    real_stream = in_stream(1:2:end);
    imag_stream = in_stream(2:2:end);
    in_stream = real_stream + 1j*imag_stream;
end


end