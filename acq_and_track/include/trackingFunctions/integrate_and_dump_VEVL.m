function [track_results,VIE,IE,IP,IL,VIL,VQE,QE,QP,QL,VQL] = integrate_and_dump_VEVL(settings,I,Q,VE,E,P,L,VL,track_results,epoch)

    % old 
    % track_results.IE(epoch) = sum(I .* E);
    % track_results.IP(epoch) = sum(I .* P);
    % track_results.IL(epoch) = sum(I .* L);
    % 
    % track_results.QE(epoch) = sum(Q .* E);
    % track_results.QP(epoch) = sum(Q .* P);
    % track_results.QL(epoch) = sum(Q .* L);


    % new
    VIE = sum(I .* VE);
    IE = sum(I .* E);
    IP = sum(I .* P);
    IL = sum(I .* L);
    VIL = sum(I .* VL);

    VQE = sum(Q .* VE);
    QE = sum(Q .* E);
    QP = sum(Q .* P);
    QL = sum(Q .* L);
    VQL = sum(Q .* VL);


end