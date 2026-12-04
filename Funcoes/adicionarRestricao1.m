
%% PASSO 8 - RESTRICAO 1: ATENDIMENTO EXCLUSIVO

fprintf('\n=== RESTRICAO 1: ATENDIMENTO EXCLUSIVO ===\n');

% Inicializar conjunto de restricoes
C1 = [];

% Percorrer cada falha
for j = 1:nFalhas

    somaAtendimentos = 0;

    % Percorrer cada equipe
    for i = 1:nEquipes

        % Indice local da falha na matriz x
        noFalha = j + 1;

        % Somar os arcos que saem da falha
        for k = 1:nNos

            if k ~= noFalha
                somaAtendimentos = somaAtendimentos + x(i, noFalha, k);
            end

        end
    end

    % Cada falha deve possuir exatamente um atendimento
    C1 = [C1, somaAtendimentos == 1];

end

fprintf('Restricao 1 adicionada com sucesso.\n');
fprintf('Quantidade de equacoes: %d\n', length(C1));
