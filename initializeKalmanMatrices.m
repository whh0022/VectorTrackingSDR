function [A,Q,P,X] = initializeKalmanMatrices(settings,nav_results)


T    = settings.T;
h0   = 2e-21;
h2   = 3e-24;


if settings.dynamic_model == "constant_velocity"

    varB = (settings.c^2)*(h0/2);
    varD = (settings.c^2)*2*(pi^2)*h2;
    varX = 20; % 20
    varY = 20; % 20   norm of the 3 should be (1,000)^2
    varZ = 20; % 20
    % or 0.0001

    Qx = varX * [(T^3)/3, (T^2)/2;...
                 (T^2)/2,  T];
    Qy = varY * [(T^3)/3, (T^2)/2;...
                 (T^2)/2,  T];
    Qz = varZ * [(T^3)/3, (T^2)/2;...
                 (T^2)/2,  T];
    Qc = [varB*T+varD*((T^3)/3), varD*((T^2)/2);...
          varD*((T^2)/2),        varD*T];
    Q0 = zeros(2);
    Q = [Qx, Q0, Q0, Q0;...
         Q0, Qy, Q0, Q0;...
         Q0, Q0, Qz, Q0;...
         Q0, Q0, Q0, Qc];



    % define A matrix
    Ab = [0,1;
        0,0];
    % constant velocity
    Ax = [0,1;
          0,0];
    Ay = [0,1;
          0,0];
    Az = [0,1;
          0,0];

    A = blkdiag(Ax,Ay,Az,Ab);
    A = expm(A*T);


    % A = [1, T, 0, 0, 0, 0, 0, 0;...
    %      0, 1, 0, 0, 0, 0, 0, 0;...
    %      0, 0, 1, T, 0, 0, 0, 0;...
    %      0, 0, 0, 1, 0, 0, 0, 0;...
    %      0, 0, 0, 0, 1, T, 0, 0;...
    %      0, 0, 0, 0, 0, 1, 0, 0;...
    %      0, 0, 0, 0, 0, 0, 1, T;...
    %      0, 0, 0, 0, 0, 0, 0, 1];

    % Walt's incoherent ramblings
    % constant velocity
    % Gamma = [0;1];
    % Q0 = zeros(2);





    % varPos   = 10^2;
    % varVel   = 1^2;
    % varBias  = 1^2;
    % varDrift = 0.1^2;
    varPos   = 1;
    varVel   = 1;
    varBias  = 1;
    varDrift = 1;
    % P = diag([varPos, varVel, varPos, varVel, varPos, varVel, varBias, varDrift]);
    P = Q;





    % initialize vector variables
    X = zeros(8,1);
    X = nav_results.Xu_save(:,end);
    X(1:2:5) = nav_results.avgECEF;
    % X(1:2:5) = [roverTruth.xECEF(end) roverTruth.yECEF(end) roverTruth.zECEF(end)];
    % mriLLA = [32.5862788968 -85.494375531676 194.811922722];
    % mriECEF = lla2ecef(mriLLA);
    % X(1:2:5) = mriECEF;


elseif settings.dynamic_model == "constant_acceleration"

    % define A matrix - constant acceleration
    Ab = [0,1;
        0,0];
    Ax = [0,1,0;
        0,0,1;
        0,0,0];
    Ay = [0,1,0;
        0,0,1;
        0,0,0];
    Az = [0,1,0;
        0,0,1;
        0,0,0];

    A = blkdiag(Ax,Ay,Az,Ab);
    A = expm(A*T);

    % define Q matrix - constant acceleration
    qx = 1;
    qy = 1;
    qz = 1;
    qd = 2e-19;

    z3  = zeros(3);
    z23 = zeros(2,3);
    z32 = zeros(3,2);

    Qx = qx.*[T^5/20   T^4/8   T^3/6;
        T^4/8    T^3/3   T^2/2;
        T^3/6    T^2/2   T    ];

    Qy = qy.*[T^5/20   T^4/8   T^3/6;
        T^4/8    T^3/3   T^2/2;
        T^3/6    T^2/2   T    ];

    Qz = qz.*[T^5/20   T^4/8   T^3/6;
        T^4/8    T^3/3   T^2/2;
        T^3/6    T^2/2   T    ];

    Qclk = [qd*T^3/3   qd*T^2/2;
        qd*T^2/2   qd*T    ];

    Q = [Qx   z3   z3   z32;
        z3   Qy   z3   z32;
        z3   z3   Qz   z32;
        z23  z23  z23  Qclk];

    % Q = Q .* 100;

    % define state covariance matrix
    varPos   = 1^2;
    varVel   = 0.1^2;
    varAcc   = 0.01^2;
    varBias  = 1^2;
    varDrift = 0.1^2;
    % P = diag([100^2 10^2, 1^2, 100^2, 10^2, 1^2, 100^2, 10^2, 1^2, 10^2, 0.1^2]);
    P = diag([varPos, varVel, varAcc, varPos, varVel, varAcc, varPos, varVel,varAcc, varBias, varDrift]);
    % P = Q;



    % initialize vector variables
    % X = nav_results.Xu_save(:,end);
    X = zeros(11,1);
    X(1:3) = [nav_results.Xu_save(1:2,end); 0];
    X(4:6) = [nav_results.Xu_save(3:4,end); 0];
    X(7:9) = [nav_results.Xu_save(5:6,end); 0];
    X(10:11) = nav_results.Xu_save(7:8,end);
    X(1:3:7) = nav_results.avgECEF;
    % X(1:2:5) = [roverTruth.xECEF(end) roverTruth.yECEF(end) roverTruth.zECEF(end)];
    % mriLLA = [32.5862788968 -85.494375531676 194.811922722];
    % mriECEF = lla2ecef(mriLLA);
    % X(1:2:5) = mriECEF;

end



end