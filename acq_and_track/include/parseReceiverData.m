function [receiverTruth] = parseReceiverData(filepath,settings)

rcvrData = readmatrix(filepath);

receiverTruth.ElapsedTime_ms = nan(1,length(rcvrData(:,1))+499);
receiverTruth.xECEF = nan(1,length(rcvrData(:,1))+499);
receiverTruth.yECEF = nan(1,length(rcvrData(:,1))+499);
receiverTruth.zECEF = nan(1,length(rcvrData(:,1))+499);
receiverTruth.gpsTOW = nan(1,length(rcvrData(:,1))+499);
receiverTruth.lla = nan(length(rcvrData(:,1))+499,3);

receiverTruth.ElapsedTime_ms(500:end) = rcvrData(:,1); % + settings.skip_seconds*1000;
receiverTruth.xECEF(500:end) = rcvrData(:,2);
receiverTruth.yECEF(500:end) = rcvrData(:,3);
receiverTruth.zECEF(500:end) = rcvrData(:,4);
receiverTruth.gpsTOW(500:end) = rcvrData(:,14) + settings.skip_seconds;

receiverTruth.lla(500:end,:) = ecef2lla([receiverTruth.xECEF(500:end)' receiverTruth.yECEF(500:end)' receiverTruth.zECEF(500:end)']);
receiverTruth.ned = NaN(size(receiverTruth.lla));

receiverTruth.lla_origin = receiverTruth.lla(501,:);
receiverTruth.ned(500:end,:) = lla2ned(receiverTruth.lla(500:end,:),receiverTruth.lla_origin,'ellipsoid');

% receiverTruth.ned_vel = NaN(size(receiverTruth.lla));
receiverTruth.ned_vel = diff(receiverTruth.ned);

end