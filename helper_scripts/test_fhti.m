% test_fhti.m -- проверка корректности функции fhti
N = 2^5;
Nn = N/2;
nn = (0:Nn-1)';
kk = (0:N-1)';

Hi = dhf_stud(nn, kk, N);       % прямоугольная матрица N/2 x N (эталон)
sigi = 5*rand(Nn, 1);           % случайный сигнал N/2 отсчётов

Speci  = Hi' * sigi;            % эталон: матричное интерполяционное ДПХ
Speci_ = fhti(sigi, N);         % наша быстрая реализация

ee2 = norm(Speci - Speci_);

fprintf('ee2 = %.3e\n', ee2);
if ee2 < 1e-10
    fprintf('[OK] fhti correct\n');
else
    fprintf('[FAIL] fhti error too large!\n');
end