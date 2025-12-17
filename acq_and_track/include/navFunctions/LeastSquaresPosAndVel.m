function [Xu] = LeastSquaresPosAndVel(pseudoranges,pseudorangeRates,Xs,Xu,W)
%UNTITLED7 Summary of this function goes here
%   Detailed explanation goes here
arguments (Input)
    pseudoranges
    pseudorangeRates
    Xs
    Xu
    W
end

arguments (Output)
    Xu
end

dX = 1e3 * ones(4,1);

while norm(dX) > 1e-3
    dr = Xs(:,1:3) - Xu(1:2:5)';

    r = vecnorm(dr, 2, 2);

    estPseudoranges = r + Xu(7);

    U = dr./r;

    H = [-U ones(length(U),1)];

    Y = pseudoranges-estPseudoranges;

    dX = (H'*W*H)\H'*W*Y;

    Xu(1:2:7) = Xu(1:2:7) + dX;
    
end

r_dot = pseudorangeRates - dot(Xs(:,5:7), U, 2);
Xu(2:2:8) = (H'*W*H)\H'*W*r_dot;

end