function [track_results,IE,IP,IL,QE,QP,QL] = integrate_and_dump_gps_new(settings,I,Q,E,P,L,track_results,epoch)

    % old 
    % track_results.IE(epoch) = sum(I .* E);
    % track_results.IP(epoch) = sum(I .* P);
    % track_results.IL(epoch) = sum(I .* L);
    % 
    % track_results.QE(epoch) = sum(Q .* E);
    % track_results.QP(epoch) = sum(Q .* P);
    % track_results.QL(epoch) = sum(Q .* L);


    % new
    IE = sum(I .* E);
    IP = sum(I .* P);
    IL = sum(I .* L);

    QE = sum(Q .* E);
    QP = sum(Q .* P);
    QL = sum(Q .* L);


end