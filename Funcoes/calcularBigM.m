
%% CALCULAR CONSTANTE BIG-M
fprintf('\n=== CALCULO DA CONSTANTE BIG-M ===\n');

% Maior tempo de deslocamento entre os nos das equipes
maiorTempoDeslocamento = max(temposPorEquipe(:));

% Soma dos tempos de reparo de todas as falhas
somaTemposReparo = sum(temposReparo);

% Maior tempo individual de reparo
maiorTempoReparo = max(temposReparo);

% Constante Big-M calculada em minutos
M = somaTemposReparo ...
    + maiorTempoReparo ...
    + (nFalhas + 1) * maiorTempoDeslocamento;

fprintf('Soma dos tempos de reparo: %.2f minutos\n', somaTemposReparo);
fprintf('Maior tempo de reparo: %.2f minutos\n', maiorTempoReparo);
fprintf('Maior tempo de deslocamento: %.2f minutos\n', maiorTempoDeslocamento);
fprintf('Quantidade de falhas: %d\n', nFalhas);
fprintf('Valor calculado de Big-M: %.2f minutos\n', M);
