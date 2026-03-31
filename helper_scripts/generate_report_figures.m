%==========================================================================
% generate_report_figures.m
% Скрипт формирования графиков для отчёта по НИРС.
%
% Что делает:
%   1. Проверяет ортонормированность матрицы Хартли Ho (полная загрузка)
%   2. Сравнивает медленный и быстрый БПХ (полная загрузка, ee1)
%   3. Сравнивает медленный и быстрый БИПХ (половинная загрузка, ee2)
%   4. Строит графики и сохраняет их как PNG в папку screenshots/
%
% Запуск: перейти в папку Experim_FHT_stud/ и выполнить этот скрипт.
%==========================================================================

% Создаём папку screenshots если её нет
if ~exist('screenshots', 'dir')
    mkdir('screenshots');
end

rng(42); % фиксируем генератор случайных чисел для воспроизводимости

%==========================================================================
%  ЧАСТЬ 1. Полная загрузка по входу (N точек -> N спектральных отсчётов)
%==========================================================================
N  = 2^5;   % размер преобразования = 32
Nn = N;     % полная загрузка: число входных отсчётов = N
nn = (0:Nn-1)';
kk = (0:N-1)';

% Ортонормированная матрица Хартли Ho = H / sqrt(N), Ho'*Ho = I
Ho = dhf_stud_utf8(nn, kk, N) / sqrt(N);

% Случайный тестовый сигнал
sigo = 5 * rand(N, 1);

% Прямое + обратное преобразование через матрицу (медленный способ)
Speco  = Ho' * sigo;   % прямое ДПХ (медленное)
sig_o  = Ho  * Speco;  % обратное ДПХ (медленное)
ee     = norm(sigo - sig_o);  % должно быть ~0 (обратимость)

% Быстрый БПХ (полная загрузка)
H      = dhf_stud_utf8(nn, kk, N);   % ортогональная (не норм.) матрица
Spec   = H' * sigo;           % медленный спектр (эталон)
Spec_  = fht(sigo, N);        % быстрый БПХ
ee1    = norm(Spec - Spec_);  % должно быть ~1e-13

fprintf('=== Полная загрузка (N=%d) ===\n', N);
fprintf('  ee  = %.4e  (обратимость: norma(sigo - Ho*Ho''*sigo))\n', ee);
fprintf('  ee1 = %.4e  (fht vs матричный метод)\n', ee1);

%--------------------------------------------------------------------------
% График 1: Исходный сигнал и восстановленный (прямое+обратное ДПХ)
%--------------------------------------------------------------------------
fig1 = figure('Visible','off','Position',[100 100 900 400]);
subplot(1,2,1);
stem(0:N-1, sigo, 'b', 'filled', 'MarkerSize', 4);
hold on;
stem(0:N-1, sig_o, 'r--', 'filled', 'MarkerSize', 3);
legend('Исходный сигнал s(n)', 'Восстановленный \hat{s}(n)', 'Location','best');
xlabel('n'); ylabel('Амплитуда');
title(sprintf('Сигнал и восстановление (ee = %.2e)', ee));
grid on;

subplot(1,2,2);
stem(0:N-1, Speco, 'k', 'filled', 'MarkerSize', 4);
xlabel('k'); ylabel('X*(k)');
title('Спектр Хартли (ортонорм. матрица Ho)');
grid on;

sgtitle('Полная загрузка: проверка обратимости ДПХ');
saveas(fig1, 'screenshots/01_full_load_signal_and_spectrum.png');
fprintf('  Сохранён: screenshots/01_full_load_signal_and_spectrum.png\n');

%--------------------------------------------------------------------------
% График 2: Сравнение медленного и быстрого БПХ (полная загрузка)
%--------------------------------------------------------------------------
fig2 = figure('Visible','off','Position',[100 100 900 500]);
subplot(2,1,1);
plot(0:N-1, Spec,  'b-o', 'MarkerSize', 5, 'LineWidth', 1.2); hold on;
plot(0:N-1, Spec_, 'r--s', 'MarkerSize', 4, 'LineWidth', 1);
legend('Медленный ДПХ (H''*s)', 'Быстрый БПХ fht(s,N)', 'Location','best');
xlabel('k'); ylabel('X(k)');
title(sprintf('Сравнение спектров: медленный vs быстрый БПХ (ee1 = %.2e)', ee1));
grid on;

subplot(2,1,2);
stem(0:N-1, abs(Spec - Spec_), 'm', 'filled', 'MarkerSize', 4);
xlabel('k'); ylabel('|Spec - Spec\_|');
title('Поточечная ошибка (норма разности)');
grid on;

sgtitle('Полная загрузка: медленный ДПХ vs быстрый БПХ');
saveas(fig2, 'screenshots/02_full_load_slow_vs_fast.png');
fprintf('  Сохранён: screenshots/02_full_load_slow_vs_fast.png\n');

%==========================================================================
%  ЧАСТЬ 2. Половинная загрузка по входу (N/2 точек -> N спектральных)
%==========================================================================
N   = 2^5;   % размер преобразования = 32
Nn  = N/2;   % половинная загрузка: число входных отсчётов = N/2 = 16
nn  = (0:Nn-1)';
kk  = (0:N-1)';

% Прямоугольная интерполяционная матрица Хартли (N/2 x N)
Hi   = dhf_stud_utf8(nn, kk, N);

% Случайный тестовый сигнал из N/2 отсчётов
sigi = 5 * rand(Nn, 1);

% Медленное интерполяционное ДПХ (эталон)
Speci  = Hi' * sigi;       % размер N x 1

% Быстрый БИПХ (половинная загрузка)
Speci_ = fhti(sigi, N);    % размер N x 1
ee2    = norm(Speci - Speci_);

fprintf('\n=== Половинная загрузка (N=%d, Nn=%d) ===\n', N, Nn);
fprintf('  ee2 = %.4e  (fhti vs матричный метод)\n', ee2);

%--------------------------------------------------------------------------
% График 3: Входной сигнал (N/2 отсчётов) и интерполированный спектр
%--------------------------------------------------------------------------
fig3 = figure('Visible','off','Position',[100 100 900 400]);
subplot(1,2,1);
stem(0:Nn-1, sigi, 'b', 'filled', 'MarkerSize', 5);
xlabel('n'); ylabel('s_i(n)');
title(sprintf('Входной сигнал (%d отсчётов)', Nn));
grid on;

subplot(1,2,2);
stem(0:N-1, Speci, 'k', 'filled', 'MarkerSize', 4);
xlabel('k'); ylabel('X_i(k)');
title(sprintf('Интерполированный спектр Хартли (%d отсчётов)', N));
grid on;

sgtitle('Половинная загрузка: входной сигнал и интерполированный спектр');
saveas(fig3, 'screenshots/03_half_load_signal_and_spectrum.png');
fprintf('  Сохранён: screenshots/03_half_load_signal_and_spectrum.png\n');

%--------------------------------------------------------------------------
% График 4: Сравнение медленного и быстрого БИПХ (половинная загрузка)
%--------------------------------------------------------------------------
fig4 = figure('Visible','off','Position',[100 100 900 500]);
subplot(2,1,1);
plot(0:N-1, Speci,  'b-o', 'MarkerSize', 5, 'LineWidth', 1.2); hold on;
plot(0:N-1, Speci_, 'r--s', 'MarkerSize', 4, 'LineWidth', 1);
legend('Медленный ДИПХ (Hi''*si)', 'Быстрый БИПХ fhti(si,N)', 'Location','best');
xlabel('k'); ylabel('X_i(k)');
title(sprintf('Сравнение спектров: медленный vs быстрый БИПХ (ee2 = %.2e)', ee2));
grid on;

subplot(2,1,2);
stem(0:N-1, abs(Speci - Speci_), 'm', 'filled', 'MarkerSize', 4);
xlabel('k'); ylabel('|Speci - Speci\_|');
title('Поточечная ошибка (норма разности)');
grid on;

sgtitle('Половинная загрузка: медленный ДИПХ vs быстрый БИПХ');
saveas(fig4, 'screenshots/04_half_load_slow_vs_fast.png');
fprintf('  Сохранён: screenshots/04_half_load_slow_vs_fast.png\n');

%--------------------------------------------------------------------------
% График 5: Визуализация матрицы Хартли (spy + heatmap)
%--------------------------------------------------------------------------
fig5 = figure('Visible','off','Position',[100 100 900 400]);
subplot(1,2,1);
H_full = dhf_stud_utf8((0:N-1)', (0:N-1)', N);
imagesc(H_full);
colorbar;
colormap(jet);
title(sprintf('Матрица Хартли H (%dx%d)', N, N));
xlabel('k (частота)'); ylabel('n (время)');
axis square;

subplot(1,2,2);
imagesc(Hi);
colorbar;
colormap(jet);
title(sprintf('Интерполяционная матрица Hi (%dx%d)', Nn, N));
xlabel('k (частота)'); ylabel('n (время)');

sgtitle('Визуализация матриц ДПХ');
saveas(fig5, 'screenshots/05_hartley_matrices.png');
fprintf('  Сохранён: screenshots/05_hartley_matrices.png\n');

%--------------------------------------------------------------------------
% График 6: Вычислительный выигрыш
%--------------------------------------------------------------------------
Ns     = [8 16 32 64 128 256 512 1024];
ops_direct_full = Ns.^2;                   % O(N^2) — медленный полный
ops_fast_full   = Ns .* log2(Ns);          % O(N*log2N) — быстрый полный
ops_direct_half = Ns.^2 / 2;              % O(N^2/2) — медленный половинный
gain_full = ops_direct_full ./ ops_fast_full;
gain_half = ops_direct_half ./ ops_fast_full;  % доп. выигрыш за половинную загрузку

fig6 = figure('Visible','off','Position',[100 100 900 450]);
subplot(1,2,1);
loglog(Ns, ops_direct_full, 'r-o', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
loglog(Ns, ops_fast_full,   'b-s', 'LineWidth', 1.5, 'MarkerSize', 6);
loglog(Ns, ops_direct_half, 'g--^', 'LineWidth', 1.5, 'MarkerSize', 6);
legend('Прямой ДПХ O(N^2)', 'Быстрый БПХ O(N\cdotlog_2N)', ...
       'Прямой ДИПХ O(N^2/2)', 'Location','best');
xlabel('N'); ylabel('Число операций');
title('Сложность алгоритмов');
grid on;

subplot(1,2,2);
semilogx(Ns, gain_full, 'b-o', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
semilogx(Ns, gain_half, 'g--^', 'LineWidth', 1.5, 'MarkerSize', 6);
legend('Выигрыш БПХ vs прямой ДПХ', 'Выигрыш БИПХ vs прямой ДИПХ', 'Location','best');
xlabel('N'); ylabel('Выигрыш (раз)');
title('Вычислительный выигрыш');
grid on;

% Отметим точку N=32
idx32 = find(Ns == 32);
text(32, gain_full(idx32)+2, sprintf('N=32: %.0fx', gain_full(idx32)), ...
     'FontSize', 9, 'Color', 'b');
text(32, gain_half(idx32)-2, sprintf('N=32: %.0fx', gain_half(idx32)), ...
     'FontSize', 9, 'Color', [0 0.5 0]);

sgtitle('Вычислительный выигрыш быстрых алгоритмов');
saveas(fig6, 'screenshots/06_computational_gain.png');
fprintf('  Сохранён: screenshots/06_computational_gain.png\n');

%==========================================================================
fprintf('\n=== Все графики сохранены в папку screenshots/ ===\n');
fprintf('Файлы для отчёта:\n');
fprintf('  01_full_load_signal_and_spectrum.png — сигнал и спектр (полная загрузка)\n');
fprintf('  02_full_load_slow_vs_fast.png        — сравнение медленного/быстрого БПХ\n');
fprintf('  03_half_load_signal_and_spectrum.png — сигнал и спектр (половинная загрузка)\n');
fprintf('  04_half_load_slow_vs_fast.png        — сравнение медленного/быстрого БИПХ\n');
fprintf('  05_hartley_matrices.png              — визуализация матриц ДПХ\n');
fprintf('  06_computational_gain.png            — вычислительный выигрыш\n');
