
%% PASSO 14 - RESTRICAO 7: DOMINIO DAS VARIAVEIS
fprintf('\n=== RESTRICAO 7: DOMINIO DAS VARIAVEIS ===\n');

% x e y ja foram declaradas como variaveis binarias
% usando binvar no arquivo declararVariaveis.m.

% Garantir que os tempos de inicio sejam nao negativos
C7 = [s >= 0];

fprintf('Restricao 7 adicionada com sucesso.\n');
fprintf('Quantidade de equacoes: %d\n', length(C7));
fprintf('Variaveis x: binarias.\n');
fprintf('Variaveis y: binarias.\n');
fprintf('Variaveis s: nao negativas.\n');
