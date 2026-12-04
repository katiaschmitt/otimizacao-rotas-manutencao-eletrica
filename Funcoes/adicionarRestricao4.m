
%% PASSO 11 - RESTRICAO 4: VINCULO ENTRE ALOCACAO E ROTA

fprintf('\n=== RESTRICAO 4: VINCULO ENTRE ALOCACAO E ROTA ===\n');

% Inicializar conjunto de restricoes
C4 = [];

% Percorrer cada equipe
for i = 1:nEquipes

    % Percorrer cada falha
    for j = 1:nFalhas

        % Indice local da falha
        noFalha = j + 1;

        saidasFalha = 0;

        % Somar os arcos que saem da falha
        for k = 1:nNos

            if k ~= noFalha
                saidasFalha = saidasFalha + x(i, noFalha, k);
            end

        end

        % Vincular alocacao e roteamento
        C4 = [C4, y(i,j) == saidasFalha];

    end
end

fprintf('Restricao 4 adicionada com sucesso.\n');
fprintf('Quantidade de equacoes: %d\n', length(C4));
