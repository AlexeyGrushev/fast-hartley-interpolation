function X = fht(x, N)
%--------------------------------------------------------------------------
% fht.m — Быстрый алгоритм дискретного преобразования Хартли (БПХ)
%         с полной загрузкой по входу (децимация по времени, radix-2).
%
% ВХОД:
%   x — вектор (N x 1) или (1 x N), N входных отсчётов сигнала
%   N — размер ДПХ (степень двойки, N >= 2)
%
% ВЫХОД:
%   X — вектор (N x 1), N отсчётов спектра Хартли
%
% ФОРМУЛА:
%   X(k) = sum_{n=0}^{N-1} x(n) * cas(2*pi*k*n/N),  k = 0..N-1
%   cas(t) = cos(t) + sin(t)
%
% ПРОВЕРКА:
%   H = dhf_stud(0:N-1, 0:N-1, N);
%   X_ref = H' * x;
%   norm(X - X_ref) должна быть ~1e-13 (погрешность машинной арифметики)
%--------------------------------------------------------------------------

n_stages = round(log2(N));
X = x(:);

% --- Шаг 1: Бит-реверс перестановка ---
idx = bitrev_indices(N, n_stages);
X = X(idx);

% --- Шаг 2: Итеративные стадии бабочек ---
for stage = 1:n_stages
    L       = 2^stage;
    half    = L / 2;
    quarter = half / 2;

    for p = 0 : L : N-1
        % k = 0: бабочка без вращения
        a = X(p+1);
        b = X(p+half+1);
        X(p+1)      = a + b;
        X(p+half+1) = a - b;

        % k = 1..quarter-1: симметричные пары
        for k = 1 : quarter-1
            w  = 2*pi*k/L;
            cw = cos(w);
            sw = sin(w);

            a = X(p+k+1);
            b = X(p+half+k+1);
            c = X(p+half-k+1);
            d = X(p+L-k+1);

            ta =  cw*b + sw*d;
            tc = -cw*d + sw*b;

            X(p+k+1)      = a + ta;
            X(p+half+k+1) = a - ta;
            X(p+half-k+1) = c + tc;
            X(p+L-k+1)    = c - tc;
        end

        % k = quarter: бабочка с w = pi/2
        if quarter >= 1
            k  = quarter;
            w  = 2*pi*k/L;
            cw = cos(w);
            sw = sin(w);
            a  = X(p+k+1);
            b  = X(p+half+k+1);
            ta = cw*b + sw*X(p+L-k+1);
            X(p+k+1)      = a + ta;
            X(p+half+k+1) = a - ta;
        end
    end
end

end

%==========================================================================
function idx = bitrev_indices(N, n)
idx = zeros(N, 1);
for i = 0:N-1
    rev = 0;
    tmp = i;
    for b = 1:n
        rev = rev * 2 + mod(tmp, 2);
        tmp = floor(tmp / 2);
    end
    idx(i + 1) = rev + 1;
end
end
