
%% PASSO 16 - MONTAR MODELO DE OTIMIZACAO
fprintf('\n=== MONTAGEM DO MODELO ===\n');

% Reunir todas as restricoes
restricoes = [C1, C2, C3, C4, C5, C6, C7, Cdiag];

% Quantidade de condicoes escalares
totalRestricoes = length(C1) ...
    + length(C2) ...
    + length(C3) ...
    + length(C4) ...
    + length(C5) ...
    + length(C6) ...
    + nFalhas ...
    + length(Cdiag);

fprintf('Restricoes reunidas com sucesso.\n');
fprintf('R1: %d\n', length(C1));
fprintf('R2: %d\n', length(C2));
fprintf('R3: %d\n', length(C3));
fprintf('R4: %d\n', length(C4));
fprintf('R5: %d\n', length(C5));
fprintf('R6: %d\n', length(C6));
fprintf('R7: %d condicoes de nao negatividade\n', nFalhas);

fprintf('Total de condicoes escalares: %d\n', totalRestricoes);
fprintf('Modelo preparado para verificacao.\n');

fprintf('Cdiag: %d condicoes (diagonal de x)\n', length(Cdiag));