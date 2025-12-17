%% Parity Check
% Code is from Akos Software Receiver
% Written by Darius Plausinaitis, Kristin Larson

%--------------------------------------------------------------------------

% Description: This Matlab function checks the Parity for a GPS word as
% specified by IS-GPS-200H (September 2013). For faster computation, this
% function uses multiplication to represent modulo-2 summation as seen in
% the GPS Interface Control Document

%--------------------------------------------------------------------------

% Inputs:

% BITS - An array of length 32 used to represent a GPS word (30 symbols)
% and the last 2 symbols of the previous word. The first 2 values in BITS
% represents the last 2 symbols of the previous word. The next 30 values
% in BITS represents the GPS word.

% BIT 1: "D29*" Bit 29 of the Previous Word
% BIT 2: "D30*" Bit 30 of the Previous Word
% BIT 3: "D1" Bit 1 of the Current Word (Start of the Preamble)
% BITS 4 - 32: "D2 - D30" Bit 2 to Bit 30 of the Current Word

%--------------------------------------------------------------------------

% Outputs:

% parityStatus - This variable outputs a 1 or -1 if the GPS word passed the
% Parity Test. The variable outputs a 0 if the GPS word did not pass the
% Parity Test.

% If parityStatus outputs a 1, the GPS word is not inverted.
% If parityStatus outputs a -1, the GPS word is inverted, and the bits in
% the word need to be flipped. 

%--------------------------------------------------------------------------

function parityStatus = ParityCheck(BITS)

%--------------------------------------------------------------------------

% Input Checks:

% There should be 32 Parity Bits inputted into ParityCheck function
if (length(BITS) ~= 32)
    error('The ParityCheck function input must be an 32 length array.');
end % if

%--------------------------------------------------------------------------

% Check if Parity Bits are Inverted

if (BITS(2) ~= 1)
    BITS(3:26) = -1.*BITS(3:26);
end % if

% Bits(3:26) were converted from "D1 - D30" to "d1 - d30"

%--------------------------------------------------------------------------

% Calculated Parity Bits (D25 - D30)

% The 6 Parity Bits of the GPS word are calculated as specificed by the
% GPS Interface Control document (IS-GPS-200H September 2013).
% Multiplication is used over Modulo-2 summation to decrease the
% computation time.
        
Parity(1) = BITS(1)*BITS(3)*BITS(4)*BITS(5)*BITS(7)*BITS(8)*BITS(12)*...
    BITS(13)*BITS(14)*BITS(15)*BITS(16)*BITS(19)*BITS(20)*BITS(22)*...
    BITS(25);

Parity(2) = BITS(2)*BITS(4)*BITS(5)*BITS(6)*BITS(8)*BITS(9)*BITS(13)*...
    BITS(14)*BITS(15)*BITS(16)*BITS(17)*BITS(20)*BITS(21)*BITS(23)*...
    BITS(26);

Parity(3) = BITS(1)*BITS(3)*BITS(5)*BITS(6)*BITS(7)*BITS(9)*BITS(10)*...
    BITS(14)*BITS(15)*BITS(16)*BITS(17)*BITS(18)*BITS(21)*BITS(22)*...
    BITS(24);
        
Parity(4) = BITS(2)*BITS(4)*BITS(6)*BITS(7)*BITS(8)*BITS(10)*BITS(11)*...
    BITS(15)*BITS(16)*BITS(17)*BITS(18)*BITS(19)*BITS(22)*BITS(23)*...
    BITS(25);
        
Parity(5) = BITS(2)*BITS(3)*BITS(5)*BITS(7)*BITS(8)*BITS(9)*BITS(11)*...
    BITS(12)*BITS(16)*BITS(17)*BITS(18)*BITS(19)*BITS(20)*BITS(23)*...
    BITS(24)*BITS(26);

Parity(6) = BITS(1)*BITS(5)*BITS(7)*BITS(8)*BITS(10)*BITS(11)*BITS(12)*...
    BITS(13)*BITS(15)*BITS(17)*BITS(21)*BITS(24)*BITS(25)*BITS(26);

%--------------------------------------------------------------------------

% Compare Calculated Parity to Inputted Parity

% The sum of the calculated Parity is compared to the Inputted Parity
% If the comparision is the same, the GPS word passes the Parity Test

if ((sum(Parity == BITS(27:32))) == 6)
    parityStatus = -1*BITS(2);           % Parity Test passes
else
    parityStatus = 0;                    % Parity Test fails
end % if
    
%--------------------------------------------------------------------------

end % function parityStatus = ParityCheck(BITS)

%--------------------------------------------------------------------------