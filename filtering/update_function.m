% function [x, P] = update_function(xbar, z, Pbar, H, R)
%     y = z - H*xbar;
%     K = Pbar*H'*inv(H*Pbar*H' + R);
%     x = xbar + K*y;
%     n = size(K,1);
%     sub_matrix = eye(n) - K*H;
%     P = sub_matrix*Pbar*sub_matrix' + K*R*K';
% end

function [x, P] = update_function(xbar, z, Pbar, H, R)
    % Compute shortest angular difference
    y = z - H*xbar;
    y = mod(y + pi, 2*pi) - pi;  % innovation wrapped to [-pi, pi]

    K = Pbar*H'/(H*Pbar*H' + R); % Kalman gain
    x = xbar + K*y;

    % Covariance update
    P = (eye(size(K,1)) - K*H)*Pbar*(eye(size(K,1)) - K*H)' + K*R*K';
end