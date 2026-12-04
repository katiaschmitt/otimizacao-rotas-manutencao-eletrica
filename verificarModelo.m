
%% PASSO 17 - VERIFICACAO ESTRUTURAL DO MODELO
fprintf('\n=== VERIFICACAO ESTRUTURAL DO MODELO ===\n');

% Dimensoes das variaveis
fprintf('\nDimensoes das variaveis:\n');
fprintf('x: %d x %d x %d\n', size(x));
fprintf('y: %d x %d\n', size(y));
fprintf('s: %d x %d\n', size(s));

% Quantidade de variaveis
fprintf('\nQuantidade de variaveis:\n');
fprintf('x: %d\n', numel(x));
fprintf('y: %d\n', numel(y));
fprintf('s: %d\n', numel(s));
fprintf('Total: %d\n', numel(x) + numel(y) + numel(s));

% Conferir tempos
fprintf('\nVerificacao dos tempos:\n');
fprintf('Menor tempo de deslocamento: %.2f minutos\n', ...
    min(temposPorEquipe(:)));
fprintf('Maior tempo de deslocamento: %.2f minutos\n', ...
    max(temposPorEquipe(:)));

fprintf('Menor tempo de reparo: %.2f minutos\n', ...
    min(temposReparo));
fprintf('Maior tempo de reparo: %.2f minutos\n', ...
    max(temposReparo));

% Conferir Big-M
fprintf('\nBig-M: %.2f minutos\n', M);

% Conferir prioridades
fprintf('\nPrioridades das falhas:\n');
disp(prioridades);

fprintf('Verificacao estrutural concluida.\n');
