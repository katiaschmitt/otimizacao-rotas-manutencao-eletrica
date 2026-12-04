%% PASSO 16 - EXIBIR SOLUCAO DO MODELO

fprintf('\n=== SOLUCAO ENCONTRADA ===\n');

% Recuperar valores das variaveis
xSolucao = value(x);
ySolucao = value(y);
sSolucao = value(s);
valorObjetivo = value(Z);

fprintf('\nValor da funcao objetivo: %.2f\n', valorObjetivo);

% Exibir alocacao das falhas
fprintf('\n=== ALOCACAO DAS FALHAS ===\n');

for i = 1:nEquipes
    fprintf('\nEquipe %d - Base: Barramento %d\n', ...
        i, bases(i));

    for j = 1:nFalhas
        if ySolucao(i,j) > 0.5
            fprintf('  Falha %d - Barramento %d\n', ...
                j, barrasFalhas(j));
        end
    end
end

% Exibir tempos de inicio dos atendimentos
fprintf('\n=== TEMPOS DE INICIO DOS ATENDIMENTOS ===\n');

for j = 1:nFalhas
    fprintf('Falha %d: %.2f minutos\n', ...
        j, sSolucao(j));
end

% Exibir deslocamentos selecionados
fprintf('\n=== DESLOCAMENTOS SELECIONADOS ===\n');

for i = 1:nEquipes
    fprintf('\nEquipe %d:\n', i);

    for j = 1:nNos
        for k = 1:nNos
            if xSolucao(i,j,k) > 0.5
                fprintf('  Barramento %d -> Barramento %d\n', ...
                    barramentosEquipes(i,j), ...
                    barramentosEquipes(i,k));
            end
        end
    end
end