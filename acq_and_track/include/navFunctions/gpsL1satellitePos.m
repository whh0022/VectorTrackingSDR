%% GPS Satellite Position Calculation
% Author: Tanner Watts, Auburn University GAVLAB

%--------------------------------------------------------------------------

% Description: This Matlab function calculates the satellite position
% and velocity for a GPS satellite in the Earth-Centered Earth-Fixed (ECEF)
% coordinate frame using the satellite ephemeris, psuedorange, and time
% of week (TOW). The function also calculates the satellite clock
% correction using the inputted ephemeris. The calculations in this
% function follow the GPS Interface Control Document, September 2013
% (GPS-IS-200H).

% NOTE: This function can only provide measurements at one instant. This
% function is not intended to calculate satellite positions at multiple
% instants. The inputs should only represent one moment in time. The
% output measurements will also only represent one moment in time.

%--------------------------------------------------------------------------

% Inputs:

% Ephemeris - This is a structural variable that provides all the
% ephemerides needed to solve for the orbital structure of the GPS
% satellite. The variable will have a length equivalent to the number of
% GPS satellites that need their position.

% TOW - (Time of Week), this is a scalar variable that provides the GPS
% time at the satellite. This time variable is required to know where the
% satellites are located on their orbital structure. The TOW should be the
% same for all satellite ephemerides and psuedoranges inputted into the
% function.
% (seconds)

% PSR - This is an array variable that provides the pseudoranges at one
% moment in time for each satellite. The variable will have size (n x 1)
% where n = number of GPS satellites.
% (meters)

%--------------------------------------------------------------------------

% Outputs:

% satPositions - This is a matrix variable that provides the satellite
% x-positon, y-position, and z-position in the ECEF coordinate frame. This
% variable with have size (n x 3) where n = number of GPS satellites.
% (meters)

% satVelocities - This is a matrix variable that provides the satellite
% x-velocity, y-velocity, and z-velocity in the ECEF coordinate frame. This
% variable will have size (n x 3) where n = number of GPS satellites.
% (meters per second)

% svClkCorr - This is an array variable that provides the satellite clock
% correction for each GPS satellite at the current time instant. This
% variable will have size (n x 1) where n = number of GPS satellites.
% (seconds)

%--------------------------------------------------------------------------

% Input-Output Example:
% N = Number of GPS satellites that need their position for a given moment
% of time.

% Inputs:
% Ephemeris = Ephemeris.SV1
%             Ephemeris.SV2
%             Ephemeris.SV3
%                  .
%                  .
%                  .
%             Ephemeris.SVN
%
% TOW = Some time value (seconds)
%
% PSR = [PSR for SV1, PSR for SV2, PSR for SV3, ..., PSR for SVN]





% Outputs:
% satPositions = [x-pos for SV1, y-pos for SV1, z-pos for SV1]
%                [       .          .          .             ]
%                [       .          .          .             ]
%                [x-pos for SVN, y-pos for SVN, z-pos for SVN]

% satVelocities = [x-vel for SV1, y-vel for SV1, z-vel for SV1]
%                 [       .              .              .     ]
%                 [       .              .              .     ]
%                 [x-vel for SVN, y-vel for SVN, z-vel for SVN]

% svClkCorr = [ClkCorr for SV1, ClkCorr for SV2, ...  ClkCorr for SVN]

%--------------------------------------------------------------------------

% Required Functions:

% checkTimeGPS - This function is used to check and correct time
% calculations for beginning of week or end of week crossovers.

%--------------------------------------------------------------------------

% Start of GPS Satellite Position Calculation Function

function [satPositions,satVelocities,svClkCorr,debug] = gpsL1satellitePos(Ephemeris,TOW,PSR,rcvrTime)

%--------------------------------------------------------------------------

[rowLength,columnLength] = size(PSR);
% This command determines how many GPS satellites there are and how many
% psuedoranges each satellite has.
% rowLength = Number of GPS Satellites
% columnLength = Number of pseudorange measurements for each satellite

for SV = 1:1:rowLength

    %--------------------------------------------------------------------------

    % Ephemerides

    % The ephemeris parameters for the current GPS satellite are decoded from
    % the inputted Ephemeris structural array variable

    % Subframe 1 Ephemerides
    weekNumber = Ephemeris(SV).weekNumber; % GPS Week Number
    % Accuracy = Ephemeris(SV).Accuracy;     % URA Index (User Range Accuracy)
    % health = Ephemeris(SV).health;         % Satellite Nav Data Health Status
    T_GD = Ephemeris(SV).T_GD;             % SV Group Delay Differential (s)
    % IODC = Ephemeris(SV).IODC;             % IODC = Issue of Data, Clock
    t_oc = Ephemeris(SV).t_oc;             % Clock Correction Reference Time (s)
    a_f2 = Ephemeris(SV).a_f2;             % Satellite Clock Correction (s/s^2)
    a_f1 = Ephemeris(SV).a_f1;             % Satellite Clock Correction (s/s)
    a_f0 = Ephemeris(SV).a_f0;             % Satellite Clock Correction (s)

    % Subframe 2 Ephemerides
    % IODE_sf2 = Ephemeris(SV).IODE_sf2;     % Issue of Data, Ephemeris for SF2
    C_rs = Ephemeris(SV).C_rs;             % Orbit Radius - Sine Harmonic (m)
    deltan = Ephemeris(SV).deltan;         % Mean Motion (semicircles/s)
    M_0 = Ephemeris(SV).M_0;               % Mean Anomaly (semicircles)
    C_uc = Ephemeris(SV).C_uc;             % Argument of Lat - Cosine Harmonic
    e = Ephemeris(SV).e;                   % Eccentricity (unitless)
    C_us = Ephemeris(SV).C_us;             % Argument of Lat - Sine Harmonic
    sqrtA = Ephemeris(SV).sqrtA;           % Sqrt of Semi-Major Axis (m^(1/2))
    t_oe = Ephemeris(SV).t_oe;             % t_oe = Ephemeris Reference Time (s)

    % Subframe 3 Ephemerides
    C_ic = Ephemeris(SV).C_ic;             % Inclination - Cosine Harmonic (rad)
    Omega_0 = Ephemeris(SV).omega_0;       % Long of Ascending Node (semicircls)
    C_is = Ephemeris(SV).C_is;             % Inclination - Sine Harmonic (rad)
    i_0 = Ephemeris(SV).i_0;               % Inclination Angle (semicircles)
    C_rc = Ephemeris(SV).C_rc;             % Orbit Radius - Cosine Harmonic (m)
    omega = Ephemeris(SV).omega;           % Argument of Perigee (semicircle)
    omegaDot = Ephemeris(SV).omegaDot;     % Right Ascension Rate (semicircls/s)
    % IODE_sf3 = Ephemeris(SV).IODE_sf3;     % Issue of Data, Ephemeris for SF3
    iDot = Ephemeris(SV).iDot;             % Inclination Rate (semicircles/s)

    %--------------------------------------------------------------------------

    % Calculating the Satellite Positions

    % Using the ephemerides and the current TOW (Time of Week), the satellite
    % positions for the current GPS satellite are calculated for the
    % Earth-Centered Earth-Fixed (ECEF) Coordinate Frame

    % Satellite Position Calculation Constants
    mu          = 3.986005e14;                  % (meters^3/seconds^2), WGS84 gravitational constant
    dot_omega_e = 7.2921151467e-5;              % rad/sec, WGS84 rotation rate
    c           = 299792458;                    % speed of light, (m/s)
    gpsPi       = 3.1415926535898;              % Pi defined by the GPS System
    F           = -4.442807633e-10;             % Relativity, (s/(m)^(1/2))

    transitTime = PSR(SV)/c;
    % Time of transit from the GPS satellite to the receiver, (seconds)

    if PSR(SV) == 0
        transmitTime = TOW;
    else
        transmitTime = rcvrTime - transitTime;
    end
    %     transmitTime = TOW(SV);

    % TOW is the GPS time at the receiver, seconds the transmit time is
    % the TOW subtracted by the transit time

    dt = transmitTime - t_oc;      % Time difference from clock correction

    dt = checkTimeGPS(dt);         % dt is checked for week crossover
    % using the checkTimeGPS function

    %     svClkCorr(SV) = a_f2*dt*dt + a_f1*dt + a_f0 - T_GD;
    svClkCorr(SV) = a_f2*dt*dt + a_f1*dt + a_f0;

    % Satellite Clock Correction, (seconds)

    time = transmitTime - svClkCorr(SV);
    % time is the corrected transmit time using the Satellite Clock
    % Correction, (seconds)

    A(SV) = (sqrtA)^2;                              % Semi-Major Axis of the Satellite Orbit, (meters)

    n_0(SV) = sqrt(mu/(A(SV)^3));                   % Computed mean motion, (semicircles)

    t_SV(SV) = time - t_oe;                         % Satellite Ephemeris Time, (seconds)
    % t_SV(SV) is the time used to calculate the satellite position

    t_SV(SV) = checkTimeGPS(t_SV(SV));              % t_SV(SV) checked and corrected for crossover

    n(SV) = n_0(SV) + deltan;                       % Corrected mean motion using Deltan,(semicircles/s)

    M(SV) = M_0 + n(SV)*t_SV(SV);                   % Corrected Mean anomaly, (semicircles)
    M(SV) = rem(M(SV) + 2*gpsPi,2*gpsPi);           % Keeps M between 0 and 360 degrees

    %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    % The Eccentric Anomaly is solved using the Newton-Rapson Method
    E(SV) = M(SV);            % E is guessed to be equal to the Mean anomaly
    Delta_E = 100;    % Delta_E is initialized to the value 100

    % The while-loop provides an iterative process to solve for E

    while (abs(Delta_E) > 1e-15) % Loop doesn't stop until E is very small

        M_init = E(SV) - e*sin(E(SV));                     % Initial Calculation
        Delta_E = (M(SV) - M_init)/(1 - e*cos(E(SV)));     % Update of Delta_E (slope)
        E(SV) = E(SV) + Delta_E;                           % Update of E

    end % while (abs(Delta_Ek) > 1e-15)

    E(SV) = rem(E(SV) + 2*gpsPi,2*gpsPi);     % Keeps E between 0 and 360 degrees
    %~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

    nu(SV) = atan2((sqrt(1-e^2)*sin(E(SV)))/(1 - e*cos(E(SV))), (cos(E(SV)) - e)/(1 - e*cos(E(SV))));              % True anomaly (semicircles)

    Phi(SV) = nu(SV) + omega;            % Argument of Latitude (radians)
    Phi(SV) = rem(Phi(SV), 2*gpsPi);     % Corrected Phi (radians)

    % Second Harmonic Perturbations
    Delta_u(SV) = C_us*sin(2*Phi(SV)) + C_uc*cos(2*Phi(SV));
    Delta_r(SV) = C_rs*sin(2*Phi(SV)) + C_rc*cos(2*Phi(SV));
    Delta_i(SV) = C_is*sin(2*Phi(SV)) + C_ic*cos(2*Phi(SV));

    u(SV) = Phi(SV) + Delta_u(SV);                 % Corrected Argument of Lat (rad)

    r(SV) = A(SV)*(1 - e*cos(E(SV))) + Delta_r(SV);    % Corrected Radius (meters)

    i(SV) = i_0 + Delta_i(SV) + iDot*t_SV(SV);     % Corrected Inclination (semicircls)

    % Satellite Positions in the Orbital Plane
    x_Orb(SV) = r(SV)*cos(u(SV));            % x-position in Orbital Frame
    y_Orb(SV) = r(SV)*sin(u(SV));            % y-position in Orbital Frame

    Omega(SV) = Omega_0 + (omegaDot - dot_omega_e)*t_SV(SV) - dot_omega_e*t_oe - dot_omega_e*(PSR(SV)/c);
    % Corrected Longitude of Ascending Node (semicircles)
    Omega(SV) = rem(Omega(SV) + 2*gpsPi, 2*gpsPi); % Keeps omega between 0 and 360 degrees

    % Satellite Positions in the ECEF Frame

    x = x_Orb(SV)*cos(Omega(SV)) - y_Orb(SV)*cos(i(SV))*sin(Omega(SV));
    % Satellite x-position in ECEF Frame (meters)

    y = x_Orb(SV)*sin(Omega(SV)) + y_Orb(SV)*cos(i(SV))*cos(Omega(SV));
    % Satellite y-position in ECEF Frame (meters)

    z = y_Orb(SV)*sin(i(SV));
    % Satellite z-position in ECEF Frame (meters)

    % Computing and Implementing Relativity Correction into SV Clock Corr
    dtr = F*e*sqrtA*sin(E(SV)); % Relativity Correction

    %--------------------------------------------------------------------------

    % Calculating the Satellite Velocities

    % Using the ephemerides, the satellite velocities are calculated with
    % respect to the Earth-Centered Earth-Fixed (ECEF) Coordinate Frame

    Edot = (n_0(SV) + deltan)/(1 - e*cos(E(SV)));  % Eccentric Anomaly Rate

    phiDot = (sqrt(1 - e^2)/(1 - e*cos(E(SV))))*Edot;
    % Argument of Latitude Rate (radians/second)

    uDot = (1 + 2*C_us*cos(2*Phi(SV)) - 2*C_uc*sin(2*Phi(SV)))*phiDot;
    % Corrected Argument of Latitude Rate (radians/second)

    rDot = 2*(C_rs*cos(2*Phi(SV)) - C_rc*sin(2*Phi(SV)))*phiDot + A(SV)*e*sin(E(SV))*Edot;
    % Radius Rate (meters/second)

    IDOT = 2*(C_is*cos(2*Phi(SV)) - C_ic*sin(2*Phi(SV)))*phiDot + iDot;
    % Corrected inclination rate (semicircles/second)

    Xdot = rDot*cos(u(SV)) - r(SV)*sin(u(SV))*uDot;
    % x-velocity in the Orbital Frame

    Ydot = rDot*sin(u(SV)) + r(SV)*cos(u(SV))*uDot;
    % y-velocity in the Orbital Frame

    Omegadot = omegaDot - dot_omega_e;
    % Corrected right ascension rate (semicircles/second)

    % Satellite Velocities in the ECEF Frame

    xdot = Xdot*cos(Omega(SV)) - Ydot*cos(i(SV))*sin(Omega(SV)) + y_Orb(SV)*sin(i(SV))*sin(Omega(SV))*IDOT - y*Omegadot;
    % x-velocity in the ECEF Frame

    ydot = Xdot*sin(Omega(SV)) + Ydot*cos(i(SV))*cos(Omega(SV)) - y_Orb(SV)*sin(i(SV))*cos(Omega(SV))*IDOT + x*Omegadot;

    zdot = Ydot*sin(i(SV)) + y_Orb(SV)*cos(i(SV))*IDOT;

    %--------------------------------------------------------------------------

    % Function Outputs

    satPositions(SV,:) = [x,y,z];
    % Satellite ECEF Positions

    satVelocities(SV,:) = [xdot,ydot,zdot];
    % Satellite ECEF Velocities

    %     svClkCorr(SV) = a_f2*dt*dt + a_f1*dt + a_f0 - T_GD + dtr;
    svClkCorr(SV) = a_f2*dt*dt + a_f1*dt + a_f0; % + dtr;
    % Satellite Clock Correction with Relativity Correction

    %--------------------------------------------------------------------------

    % End of GPS Satellite Position Calculation Function

end % for SV = 1:1:rowLength
debug.A = A;
debug.n_0 = n_0;
debug.n = n;
debug.M = M;
debug.nu = nu;
debug.Phi = Phi;
debug.E = E;
debug.Delta_u = Delta_u;
debug.Delta_r = Delta_r;
debug.Delta_i = Delta_i;
debug.u = u;
debug.r = r;
debug.i = i;
debug.x_Orb = x_Orb;
debug.y_Orb = y_Orb;
debug.Omega = Omega;
debug.t = t_SV;

end % function

%--------------------------------------------------------------------------