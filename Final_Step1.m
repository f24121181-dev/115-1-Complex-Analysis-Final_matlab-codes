%% 第一套：F(z) = A + c * \int_0^z \zeta^(-1/2) d\zeta （上半平面折成第一象限）
clear; clc;

%% 1. 參數設定（設 A = 0, c = 1/2 則解析解為 sqrt(z)，可自行調整）
A = 0;
c = 1/2;

%% 2. 建立含實數軸 (y = 0) 的上半平面網格（放大原像區域）
R = 10;
step = 0.5;
x_vec = -R : step : R;
y_vec = 0 : step : R;
[X0, Y0] = meshgrid(x_vec, y_vec);
Z0 = X0 + 1i * Y0;

%% 3. 依照分 Case 計算目標像 F(z)
fprintf('【第一套】開始計算 %d 個網格點的 F(z)...\n', numel(Z0));
F_val = zeros(size(Z0));
for k = 1:numel(Z0)
    F_val(k) = eval_F1_piecewise(Z0(k), A, c);
end
fprintf('積分完成，開始播放折疊動畫！\n');

U = real(F_val);
V = imag(F_val);

%% 4. 初始化圖形物件（原像狀態 s = 0）
[cx, cy] = meshgrid(1:size(X0, 2), 1:size(X0, 1));
checker = mod(cx + cy, 2);

figure('Color', 'w', 'Position', [100, 100, 820, 620]);
h_surf = surf(X0, Y0, zeros(size(X0)), checker, ...
    'FaceColor', 'texturemap', 'EdgeColor', [0.35 0.35 0.35]);
hold on;

% 實軸兩段邊界：藍線 (x <= 0 折成正虛軸)、紅線 (x >= 0 留在正實軸)
idx_blue = (x_vec <= 0);
idx_red  = (x_vec >= 0);

h_blue = plot(X0(1, idx_blue), Y0(1, idx_blue), 'b-', 'LineWidth', 2.5);
h_red  = plot(X0(1, idx_red),  Y0(1, idx_red),  'r-', 'LineWidth', 2.5);

% 標記唯一分支點 z = 0
idx_z0 = find(abs(x_vec - 0) < 1e-12, 1);
h_pts = plot(X0(1, idx_z0), Y0(1, idx_z0), 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 7);

view(2); axis equal; grid on;
all_X = [X0(:); U(:)];
all_Y = [Y0(:); V(:)];
xlim([min(all_X) - 0.3, max(all_X) + 0.3]);
ylim([min(all_Y) - 0.3, max(all_Y) + 0.3]);
xlabel('Re'); ylabel('Im');
h_title = title('【第一套】同倫變形進度 s = 0.00 （原像 z 平面）');

%% 5. 執行動畫迴圈並匯出 GIF
gif_name = 'folding_case1.gif';
n_frames = 50;
s_list = 0.5 * (1 - cos(linspace(0, pi, n_frames)));

s = s_list(1);
drawnow;
frame = getframe(gcf);
[im_ind, cm] = rgb2ind(frame.cdata, 256);
imwrite(im_ind, cm, gif_name, 'gif', 'LoopCount', inf, 'DelayTime', 0.06);
pause(0.5);

for idx = 2:numel(s_list)
    s = s_list(idx);
    curr_X = (1 - s) * X0 + s * U;
    curr_Y = (1 - s) * Y0 + s * V;
    
    h_surf.XData = curr_X;
    h_surf.YData = curr_Y;
    
    h_blue.XData = curr_X(1, idx_blue);
    h_blue.YData = curr_Y(1, idx_blue);
    h_red.XData  = curr_X(1, idx_red);
    h_red.YData  = curr_Y(1, idx_red);
    
    h_pts.XData = curr_X(1, idx_z0);
    h_pts.YData = curr_Y(1, idx_z0);
    
    h_title.String = sprintf('【第一套】同倫變形進度 s = %.2f  ((1-s)z + sF(z))', s);
    drawnow;
    
    frame = getframe(gcf);
    [im_ind, cm] = rgb2ind(frame.cdata, 256);
    imwrite(im_ind, cm, gif_name, 'gif', 'WriteMode', 'append', 'DelayTime', 0.06);
    pause(0.03);
end
fprintf('動畫已儲存至：%s\n', fullfile(pwd, gif_name));

%% 6. 分 Case 積分函數（筆記第一條）
function val = eval_F1_piecewise(z, A, c)
    tol = 1e-12;
    % Case (ii): z = 0
    if abs(z) < tol
        val = A;
        return;
    end
    % Case (i): z \neq 0（上半平面含實軸沿直線積分，輻角在 [0, pi] 不跨負實軸割線）
    integrand_i = @(tau) 1 ./ sqrt(tau .* z);
    val = A + c * z * integral(integrand_i, 0, 1, 'RelTol', 1e-7, 'AbsTol', 1e-9);
end
