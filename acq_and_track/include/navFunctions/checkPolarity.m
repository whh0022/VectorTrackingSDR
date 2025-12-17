%% Polarity Check 
% Author: Tanner Watts, Auburn University GAVLAB

%--------------------------------------------------------------------------

% Description: This Matlab function checks the polarity of a GPS 
% Navigation Message word and corrects the polarity if necessary. The 
% polarity is checked using the last bit of the previous word (D30Star).

% During the transmission of a GPS signal from satellite to receiver, the
% signal can become inverted which causes the navigation message to become
% "flipped". If the navigation message is not checked and corrected for
% the conventional polarity, the decoded navigation message will be 
% incorrect.

% If the last bit of the previous word, D30Star, is a '1', the GPS word
% is required to have its first 24 bits inverted. If D30Star is a '0', the
% GPS word does not have to be inverted.

% If the GPS word is required to be corrected for polarity, the first 24
% bits are inverted (0's become 1's AND 1's become 0's). The last 6 bits
% of the GPS word, the Parity, are not corrected because they will be
% needed to check if the next GPS word has the correct polarity.

%--------------------------------------------------------------------------

% Inputs:

% word - This is the GPS word being checked and corrected for polarity.
% This variable is required to enter the function as a character array and
% should only contain binary symbols (1's and 0's).

% D30Star - This is the last bit (30th bit) of the previous word being used
% to check the current word's polarity. This variable is required to enter
% the function as a character array and should only contain a binary symbol
% (1 or a 0).

%--------------------------------------------------------------------------

% Outputs:

% word - This is the inputted GPS word with the correct polarity. Now the
% word will be okay for navigation message decoding.

%--------------------------------------------------------------------------

% Polarity Check Function Starts

function word = checkPolarity(word,D30Star)

%--------------------------------------------------------------------------

% Input Checks:

% Both the word and D30Star variables are required to enter the function
% as character arrays.

if (ischar(word) == 0)
    error('The inputted word variable must be a character array.');
end % if

if (ischar(D30Star) == 0)
    error('The inputted D30Star variable must be a character array.');
end % if


% Both the word and D30Star variables are required to only contain binary
% elements (1's and 0's) to enter the function.

for j = 1:1:30
    
if ((bin2dec(word(j)) == 1) || (bin2dec(word(j)) == 0))
else
    error('The inputted word variable must only contain binary elements.');
end % if

end % for j = 1:1:30

if ((bin2dec(D30Star) == 1) || (bin2dec(D30Star) == 0))
else
    error('The D30Star variable must only contain binary elements.');
end % if

%--------------------------------------------------------------------------

% Polarity Check and Correction Algorithm
 
% if (D30Star == '1')
% % If the last bit of the previous word is 1, the bits for this word must
% % be inverted (0's become 1's AND 1's become 0's).
   
% Only 24 of the word's 30 bits are inverted, the parity (last 6 bits)
% should not be inverted, they must stay the same so then the next 
% word can have a polarity check using this word's parity (last bit).     

if (D30Star == '1')
    
    dataLength = length(word(1:24));
    temp(1:dataLength) = '1';
    
    invertMask = bin2dec(char(temp));
    
    word(1:24) = dec2bin(bitxor(bin2dec(word(1:24)), invertMask),dataLength);
    
end % if (D30Star == '1')

% Only 24 of the word's 30 bits are inverted, the parity (last 6 bits)
% should not be inverted, they must stay the same so then the next 
% word can have a polarity check using this word's parity (last bit). 

%--------------------------------------------------------------------------

% Polarity Check Function Ends

end % function word = checkPolarity(word,D30Star)

%--------------------------------------------------------------------------