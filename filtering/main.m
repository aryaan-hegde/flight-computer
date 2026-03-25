dt = 0.1;
F = [1 dt; 0 1];
B = [dt; 0];
sigma_theta = 2*pi/3;
sigma_bias = 0.033;
P0 = [sigma_theta^2 0; 0 sigma_bias^2];
H = [1 0];
Q = [0.01^2, 0; 0, 1e-5^2];
R = 0.01^2;

x0 = [0; 0];
x = x0;
P = P0;

s = serialport("COM3", 115200);
configureTerminator(s, "CR/LF");
flush(s);

g = 9.81;
rad_to_deg = 180/pi;

window_size = 5;
fig = figure;
fig.Color = [0 0 0];
ax = gca;
ax.Color = [0 0 0];
ax.XColor = [1 1 1];
ax.YColor = [1 1 1];
h_raw = animatedline('Color','g','LineWidth',1.5,'DisplayName','Raw Pitch');
h_filt = animatedline('Color','y','LineWidth',1.5,'DisplayName','Filtered Pitch');
ax = gca;
ax.YLim = [-90 90];
xlabel('Time (s)');
ylabel('Pitch (deg)');
grid on;

t = 0;

while true
    line = readline(s);
    
    if ~ischar(line) && ~isstring(line)
        continue;
    end
    
    data = sscanf(line, '%f,%f,%f,%f,%f,%f');
    
    if numel(data) ~= 6
        continue;
    end
    accel = g * data(1:3);
    gyro = data(4:6);
    ax_val = accel(1); ay_val = accel(2); az_val = accel(3);
    gx_val = gyro(1); gy_val = gyro(2); gz_val = gyro(3);
    u = gx_val;
    pitch = atan2(-ax_val, sqrt(ay_val^2 + az_val^2)) * rad_to_deg;
    [xbar, Pbar] = predict_function(x, u, F, B, P, Q);
    [x, P] = update_function(xbar, pitch/rad_to_deg, Pbar, H, R);
    addpoints(h_raw, t, pitch);
    addpoints(h_filt, t, x(1)*rad_to_deg);
    if t > window_size
        ax.XLim = [t - window_size, t];
    else
        ax.XLim = [0, window_size];
    end
    drawnow limitrate;
    t = t + dt;
    fprintf('Measure=%.2f,Filter=%.2f\n', pitch, x(1)*rad_to_deg);
end