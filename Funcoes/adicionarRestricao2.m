
%% PASSO 9 - RESTRICAO 2: CONSERVACAO DE FLUXO

fprintf('\n=== RESTRICAO 2: CONSERVACAO DE FLUXO ===\n');

% Inicializar conjunto de restricoes
C2 = [];

% Percorrer cada equipe
for i = 1:nEquipes

    % Percorrer cada falha
    for j = 1:nFalhas

        % Indice local da falha
        noFalha = j + 1;

        entradas = 0;
        saidas = 0;

        % Somar arcos que chegam e saem da falha
        for k = 1:nNos

            if k ~= noFalha

                entradas = entradas + x(i, k, noFalha);
                saidas = saidas + x(i, noFalha, k);

            end

        end

        % Conservacao de fluxo
        C2 = [C2, entradas == saidas];

    end
end

fprintf('Restricao 2 adicionada com sucesso.\n');
fprintf('Quantidade de equacoes: %d\n', length(C2));
