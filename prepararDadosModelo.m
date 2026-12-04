
%% PASSO 4 - PREPARAR DADOS PARA O MODELO

fprintf('\n=== PREPARACAO DOS DADOS DO MODELO ===\n');

% 1. Identificadores das equipes
equipes = (1:cenario.numeroEquipes)';

% 2. Identificadores das falhas
falhas = (1:cenario.numeroFalhas)';

% 3. Barramentos que representam as bases das equipes
bases = cenario.basesEquipes;

% 4. Barramentos onde ocorreram as falhas
barrasFalhas = cenario.barrasFalhas;

% 5. Prioridades e tempos de reparo
prioridades = cenario.prioridades;
temposReparo = cenario.tempoReparoMin;

% 6. Matriz de tempos de deslocamento, em minutos
temposDeslocamento = T_min;

% 7. Pesos da funcao objetivo
alpha = cenario.alpha;
beta = cenario.beta;

% 8. Exibir resumo dos dados preparados
fprintf('\nEquipes: %d\n', numel(equipes));
fprintf('Falhas: %d\n', numel(falhas));
fprintf('Barramentos da rede: %d\n', size(mpc.bus, 1));

fprintf('\nBases das equipes:\n');
disp(bases);

fprintf('Barramentos das falhas:\n');
disp(barrasFalhas);

fprintf('Prioridades:\n');
disp(prioridades);

fprintf('Tempos de reparo (minutos):\n');
disp(temposReparo);

fprintf('Dimensoes da matriz de deslocamento:\n');
disp(size(temposDeslocamento));

fprintf('\nAlpha = %.2f\n', alpha);
fprintf('Beta = %.2f\n', beta);

fprintf('\nPreparacao dos dados concluida.\n');
