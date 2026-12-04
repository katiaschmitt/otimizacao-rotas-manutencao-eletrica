
%% PASSO 5 - PREPARAR PONTOS DE ROTEAMENTO

fprintf('\n=== PONTOS DE ROTEAMENTO ===\n');

% Bases das equipes
bases = cenario.basesEquipes;

% Barramentos das falhas
barrasFalhas = cenario.barrasFalhas;

% Reunir os barramentos envolvidos no problema
pontosRoteamento = unique([bases; barrasFalhas]);

fprintf('Quantidade de bases: %d\n', numel(bases));
fprintf('Quantidade de falhas: %d\n', numel(barrasFalhas));
fprintf('Quantidade de barramentos distintos envolvidos: %d\n', ...
    numel(pontosRoteamento));

fprintf('\nBarramentos envolvidos no roteamento:\n');
disp(pontosRoteamento);

% Identificar coincidencias entre bases e falhas
fprintf('\nVerificacao de falhas localizadas em bases:\n');

for j = 1:cenario.numeroFalhas
    equipesNaBase = find(bases == barrasFalhas(j));

    if ~isempty(equipesNaBase)
        fprintf(['Falha %d: barramento %d coincide com a base ', ...
            'da equipe %d.\n'], ...
            j, barrasFalhas(j), equipesNaBase);
    end
end

fprintf('\nPreparacao dos pontos concluida.\n');
