%% 1. 參數設定（對應公式 A = 0, c = 1/4，可自行修改）
A = 0;
c = 1/4;

%% 2. 建立含實數軸 (y = 0) 的上半平面網格（放大原像區域）
R = 10;                           % 設定原像半徑大小，想再更大可直接改 R = 15 或 20
step = 0.5;                      % 網格間距（建議設為 1 的因數，確保 0 和 1 都在節點上）
x_vec = 0 : step : R;           % 實部 [-R, R]
y_vec = 0 : step : R;            % 虛部 [0, R]（保持包含 y = 0 實數軸）
[X0, Y0] = meshgrid(x_vec, y_vec);
Z0 = X0 + 1i * Y0;

%% 3. 依照手寫筆記三種 Case 預先計算目標像 F(z)（加快容許誤差並顯示進度）
fprintf('開始計算 %d 個網格點的 F(z)...\n', numel(Z0));
F_val = zeros(size(Z0));
for k = 1:numel(Z0)
    F_val(k) = eval_F_piecewise(Z0(k), A, c);
end
fprintf('積分完成，開始播放折疊動畫！\n');

U = real(F_val);
V = imag(F_val);

%% 4. 初始化圖形物件（原像狀態 s = 0）
[cx, cy] = meshgrid(1:size(X0, 2), 1:size(X0, 1));
checker = mod(cx + cy, 2);

figure('Color', 'w', 'Position', [150, 120, 820, 620]);

% 建立 texturemap 曲面物件，後續直接更新 h_surf.XData 與 h_surf.YData
h_surf = surf(X0, Y0, zeros(size(X0)), checker, ...
    'FaceColor', 'texturemap', 'EdgeColor', [0.35 0.35 0.35]);
hold on;

% 區分實軸三段邊界線的索引，方便觀察在 z=0 與 z=1 處的折疊
idx_blue  = (x_vec <= 0);
idx_green = (x_vec >= 0 & x_vec <= 1);
idx_red   = (x_vec >= 1);

h_blue  = plot(X0(1, idx_blue),  Y0(1, idx_blue),  'b-', 'LineWidth', 2.5);
h_green = plot(X0(1, idx_green), Y0(1, idx_green), 'g-', 'LineWidth', 2.5);
h_red   = plot(X0(1, idx_red),   Y0(1, idx_red),   'r-', 'LineWidth', 2.5);

% 標記兩個分支點 z = 0 與 z = 1 的移動軌跡
idx_z0 = find(abs(x_vec - 0) == min(abs(x_vec - 0)), 1);
idx_z1 = find(abs(x_vec - 1) == min(abs(x_vec - 1)), 1);
h_pts = plot([X0(1, idx_z0), X0(1, idx_z1)], [Y0(1, idx_z0), Y0(1, idx_z1)], ...
    'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 7);

view(2);
axis equal;
grid on;
% 固定座標軸範圍以同時容納原像與最終像，避免動畫過程中畫面跳動
all_X = [X0(:); U(:)];
all_Y = [Y0(:); V(:)];
xlim([min(all_X) - 0.3, max(all_X) + 0.3]);
ylim([min(all_Y) - 0.3, max(all_Y) + 0.3]);
xlabel('Re');
ylabel('Im');
h_title = title('同倫變形進度 s = 0.00 （原像 z 平面）');

%% 5. 執行動畫迴圈：從 s = 0 (原像 z) 逐漸折疊到 s = 1 (像 F(z))，並輸出 GIF
gif_name = 'folding_process.gif';
n_frames = 50;
s_list = 0.5 * (1 - cos(linspace(0, pi, n_frames)));

% 先畫出 s = 0 的第一幀並建立 GIF
s = s_list(1);
h_title.String = sprintf('同倫變形進度 s = %.2f  （原像 z 平面）', s);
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

    h_blue.XData  = curr_X(1, idx_blue);
    h_blue.YData  = curr_Y(1, idx_blue);

    h_green.XData = curr_X(1, idx_green);
    h_green.YData = curr_Y(1, idx_green);

    h_red.XData   = curr_X(1, idx_red);
    h_red.YData   = curr_Y(1, idx_red);

    h_pts.XData = [curr_X(1, idx_z0), curr_X(1, idx_z1)];
    h_pts.YData = [curr_Y(1, idx_z0), curr_Y(1, idx_z1)];

    h_title.String = sprintf('同倫變形進度 s = %.2f  ((1-s)z + sF(z))', s);

    drawnow limitrate;
    drawnow;

    % 附加每一幀到 GIF
    frame = getframe(gcf);
    [im_ind, cm] = rgb2ind(frame.cdata, 256);
    imwrite(im_ind, cm, gif_name, 'gif', 'WriteMode', 'append', 'DelayTime', 0.06);

    pause(0.04);
end
fprintf('動畫已儲存至目前資料夾：%s\n', fullfile(pwd, gif_name));

%% 6. 對應手寫筆記的三種 Case 函數
function val = eval_F_piecewise(z, A, c)
    tol = 1e-12;
    
    % Case (ii): z = 0
    if abs(z) < tol
        val = A;
        return;
    end
    
    % Case (iii): z \in R_{\ge 1}
    if abs(imag(z)) < tol && real(z) >= 1 - tol
        x = real(z);
        integrand_iii = @(t) inv_sqrt_branch((x/2)*((1 + cos(t)) + 1i*sin(t))) ...
                             .* (x/2) .* (-sin(t) + 1i*cos(t));
        val = A + c * integral(integrand_iii, -pi, 0, 'RelTol', 1e-9, 'AbsTol', 1e-11);
        return;
    end
    
    % Case (i): z \notin {0} \cup R_{\ge 1}
    integrand_i = @(t) inv_sqrt_branch(t .* z);
    val = A + c * z * integral(integrand_i, 0, 1, 'RelTol', 1e-9, 'AbsTol', 1e-11);
end

function out = inv_sqrt_branch(zeta)
    out = 1 ./ (sqrt(zeta) .* sqrt(zeta - 1));
end
