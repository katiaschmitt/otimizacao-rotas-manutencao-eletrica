
%% PASSO 10 - RESTRICAO 3: SAIDA DA BASE

fprintf('\n=== RESTRICAO 3: SAIDA DA BASE ===\n');

% Inicializar conjunto de restricoes
C3 = [];

% Percorrer cada equipe
for i = 1:nEquipes

    saidasBase = 0;

    % A base corresponde ao indice local 1
    % Somar os arcos que saem da base
    for k = 2:nNos

        saidasBase = saidasBase + x(i, 1, k);

    end

    % Cada equipe pode sair da base no maximo uma vez
    C3 = [C3, saidasBase <= 1];

end

fprintf('Restricao 3 adicionada com sucesso.\n');
fprintf('Quantidade de equacoes: %d\n', length(C3));
