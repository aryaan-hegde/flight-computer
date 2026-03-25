function [xbar, Pbar] = predict_function(x, u, F, B, P, Q)
    xbar = F*x + B*u;
    Pbar = F*P*F' + Q;
end