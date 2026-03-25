function [theta_true, theta_dot_true, theta_meas, omega_meas] = generate_measurements(dt, N)
    % Generate random smooth angular motion
    theta_true = zeros(1,N);
    theta_dot_true = zeros(1,N);
    rng(0);
    omega_random = 0.5*randn(1,N);
    for k = 2:N
        theta_dot_true(k) = omega_random(k);
        theta_true(k) = theta_true(k-1) + theta_dot_true(k)*dt;
    end
    theta_dot_true = filter(ones(1,5)/5,1,theta_dot_true); % smooth
    
    % True sensor parameters
    bias = 0.05;
    sigma_gyro = 0.01;
    sigma_accel = 0.05;
    
    % Simulate measurements
    omega_meas = theta_dot_true + bias + sigma_gyro*randn(1,N);
    theta_meas = theta_true + sigma_accel*randn(1,N);
    
    % Wrap angles
    theta_true = mod(theta_true, 2*pi);
    theta_meas  = mod(theta_meas, 2*pi);
end