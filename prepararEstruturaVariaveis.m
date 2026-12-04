
%% PASSO 6 - PREPARAR ESTRUTURA DAS VARIAVEIS

fprintf('\n=== ESTRUTURA DAS VARIAVEIS ===\n');

% Quantidade de equipes e falhas
nEquipes = cenario.numeroEquipes;
nFalhas = cenario.numeroFalhas;

% Bases das equipes e barramentos das falhas
bases = cenario.basesEquipes;
barrasFalhas = cenario.barrasFalhas;

% Cada equipe possui uma base e os cinco pontos de falha
nNos = nFalhas + 1;

% Matriz com os barramentos reais de cada equipe
barramentosEquipes = zeros(nEquipes, nNos);

for i = 1:nEquipes

    % Primeiro no: base da equipe
    barramentosEquipes(i, 1) = bases(i);

    % Demais nos: barramentos das falhas
    barramentosEquipes(i, 2:end) = barrasFalhas';

end

% Preparar matriz de tempos para cada equipe
temposPorEquipe = zeros(nEquipes, nNos, nNos);

for i = 1:nEquipes

    for j = 1:nNos

        for k = 1:nNos

            origem = barramentosEquipes(i, j);
            destino = barramentosEquipes(i, k);

            temposPorEquipe(i, j, k) = T_min(origem, destino);

        end
    end
end

% Exibir estrutura
fprintf('\nQuantidade de equipes: %d\n', nEquipes);
fprintf('Quantidade de falhas: %d\n', nFalhas);
fprintf('Nos por equipe: %d\n', nNos);

fprintf('\nBarramentos representados por equipe:\n');
disp(barramentosEquipes);

fprintf('\nDimensoes da matriz de tempos por equipe:\n');
disp(size(temposPorEquipe));

fprintf('\nTempo da base da equipe 3 ate a falha 4:\n');
disp(temposPorEquipe(3, 1, 5));

fprintf('\nEstrutura preparada com sucesso!\n');
