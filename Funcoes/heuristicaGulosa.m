function rotas = heuristicaGulosa(cenario, T_min, criterio)
% HEURISTICAGULOSA Algoritmos 2 e 3 (coordenacao centralizada e miope).
% A cada passo, a equipe livre mais cedo (empate: menor indice) recebe:
%   criterio = 'nearest'  -> a falha pendente mais proxima (Algoritmo 2)
%                            empate: menor indice de falha
%   criterio = 'priority' -> a falha pendente de maior prioridade (Algoritmo 3)
%                            empate: menor distancia; depois menor indice

    bases = cenario.basesEquipes(:);
    F = cenario.barrasFalhas(:);
    w = cenario.prioridades(:);
    tau = cenario.tempoReparoMin(:);
    nE = numel(bases);

    pendentes = 1:numel(F);
    pos = bases;
    t = zeros(nE, 1);
    rotas = cell(nE, 1);

    while ~isempty(pendentes)
        [~, i] = min(t);                       % equipe livre mais cedo
        d = T_min(pos(i), F(pendentes));
        d = d(:);

        switch criterio
            case 'nearest'
                chave = [d, pendentes(:)];
            case 'priority'
                chave = [-w(pendentes), d, pendentes(:)];
            otherwise
                error('Criterio deve ser ''nearest'' ou ''priority''.');
        end
        [~, ordem] = sortrows(chave);
        k = ordem(1);
        j = pendentes(k);

        t(i) = t(i) + d(k) + tau(j);
        pos(i) = F(j);
        rotas{i}(end+1) = j;
        pendentes(k) = [];
    end
end
