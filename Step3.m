%% 第二套：F(z) = A + c * \int_0^z (\zeta(\zeta-1)(\zeta-t))^(-1/2) d\zeta （上半平面折成矩形）
clear; clc;

%% 1. 參數設定
A = 0;
c = 1/8;
t_branch = 1.5;   % 第三個分支點位置

%% 2. 建立含實數軸 (y = 0) 的上半平面網格（放大原像區域）
R = 10;
step = 0.5;     % 步長 0.5 確保 0, 1, 2(t) 都精準落在網格節點上
x_vec = -R : step : R;
y_vec = 0 : step : R;
[X0, Y0] = meshgrid(x_vec, y_vec);
Z0 = X0 + 1i * Y0;

%% 3. 依照分 Case 計算目標像 F(z)
fprintf('【第二套】開始計算 %d 個網格點的 F(z)...\n', numel(Z0));
F_val = zeros(size(Z0));
for k = 1:numel(Z0)
    F_val(k) = eval_F3_piecewise(Z0(k), A, c, t_branch);
end
fprintf('積分完成，開始播放折疊動畫！\n');

U = real(F_val);
V = imag(F_val);

%% 4. 初始化圖形物件（原像狀態 s = 0）
[cx, cy] = meshgrid(1:size(X0, 2), 1:size(X0, 1));
checker = mod(cx + cy, 2);

figure('Color', 'w', 'Position', [120, 120, 820, 620]);
h_surf = surf(X0, Y0, zeros(size(X0)), checker, ...
    'FaceColor', 'texturemap', 'EdgeColor', [0.35 0.35 0.35]);
hold on;

% 實軸四段邊界對應矩形四條邊：
% 藍: (-inf, 0], 綠: [0, 1], 紅: [1, 2], 洋紅: [2, +inf)
idx_blue    = (x_vec <= 0);
idx_green   = (x_vec >= 0 & x_vec <= 1);
idx_red     = (x_vec >= 1 & x_vec <= t_branch);
idx_magenta = (x_vec >= t_branch);

h_blue    = plot(X0(1, idx_blue),    Y0(1, idx_blue),    'b-', 'LineWidth', 2.5);
h_green   = plot(X0(1, idx_green),   Y0(1, idx_green),   'g-', 'LineWidth', 2.5);
h_red     = plot(X0(1, idx_red),     Y0(1, idx_red),     'r-', 'LineWidth', 2.5);
h_magenta = plot(X0(1, idx_magenta), Y0(1, idx_magenta), 'm-', 'LineWidth', 2.5);

% 標記三個分支點 z = 0, z = 1, z = t
idx_z0 = find(abs(x_vec - 0) < 1e-12, 1);
idx_z1 = find(abs(x_vec - 1) < 1e-12, 1);
idx_zt = find(abs(x_vec - t_branch) < 1e-12, 1);
h_pts = plot([X0(1, idx_z0), X0(1, idx_z1), X0(1, idx_zt)], ...
             [Y0(1, idx_z0), Y0(1, idx_z1), Y0(1, idx_zt)], ...
             'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 7);

view(2); axis equal; grid on;
all_X = [X0(:); U(:)];
all_Y = [Y0(:); V(:)];
xlim([min(all_X) - 0.3, max(all_X) + 0.3]);
ylim([min(all_Y) - 0.3, max(all_Y) + 0.3]);
xlabel('Re'); ylabel('Im');
h_title = title('【第二套】同倫變形進度 s = 0.00 （原像 z 平面）');

%% 5. 執行動畫迴圈並匯出 GIF
gif_name = 'folding_case3_rectangle.gif';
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
    
    h_blue.XData    = curr_X(1, idx_blue);
    h_blue.YData    = curr_Y(1, idx_blue);
    h_green.XData   = curr_X(1, idx_green);
    h_green.YData   = curr_Y(1, idx_green);
    h_red.XData     = curr_X(1, idx_red);
    h_red.YData     = curr_Y(1, idx_red);
    h_magenta.XData = curr_X(1, idx_magenta);
    h_magenta.YData = curr_Y(1, idx_magenta);
    
    h_pts.XData = [curr_X(1, idx_z0), curr_X(1, idx_z1), curr_X(1, idx_zt)];
    h_pts.YData = [curr_Y(1, idx_z0), curr_Y(1, idx_z1), curr_Y(1, idx_zt)];
    
    h_title.String = sprintf('【第二套】同倫變形進度 s = %.2f  ((1-s)z + sF(z))', s);
    drawnow;
    
    frame = getframe(gcf);
    [im_ind, cm] = rgb2ind(frame.cdata, 256);
    imwrite(im_ind, cm, gif_name, 'gif', 'WriteMode', 'append', 'DelayTime', 0.06);
    pause(0.03);
end
fprintf('動畫已儲存至：%s\n', fullfile(pwd, gif_name));

%% 6. 分 Case 積分函數（筆記第三條：三個分支點 0, 1, t）
function val = eval_F3_piecewise(z, A, c, t_branch)
    tol = 1e-12;
    
    % Case (ii): z = 0
    if abs(z) < tol
        val = A;
        return;
    end
    
    % Case (iii): z \in R_{\ge 1}（走下半圓弧同時繞過實軸奇點 1 與 t_branch）
    if abs(imag(z)) < tol && real(z) >= 1 - tol
        x = real(z);
        integrand_iii = @(tau) inv_sqrt_branch3((x/2)*((1 + cos(tau)) + 1i*sin(tau)), t_branch) ...
                               .* (x/2) .* (-sin(tau) + 1i*cos(tau));
        val = A + c * integral(integrand_iii, -pi, 0, 'RelTol', 1e-7, 'AbsTol', 1e-9);
        return;
    end
    
    % Case (i): z \notin {0} \cup R_{\ge 1}（走直線路徑）
    integrand_i = @(tau) inv_sqrt_branch3(tau .* z, t_branch);
    val = A + c * z * integral(integrand_i, 0, 1, 'RelTol', 1e-7, 'AbsTol', 1e-9);
end

% 輔助函數：拆開三個獨立平方根，確保下半圓與上半平面路徑上分支連續不跳號
function out = inv_sqrt_branch3(zeta, t_branch)
    out = 1 ./ (sqrt(zeta) .* sqrt(zeta - 1) .* sqrt(zeta - t_branch));
end
