function rotas = despachoIndependente(cenario, T_min)
% DESPACHOINDEPENDENTE Algoritmo 1: despacho sem coordenacao.
% Fase 1: cada falha vai para a equipe cuja ORIGEM e mais proxima
%         (empate: menor indice de equipe).
% Fase 2: cada equipe sequencia sozinha as suas falhas, sempre indo para a
%         mais proxima da posicao atual (empate: menor indice de falha).

    bases = cenario.basesEquipes(:);
    F = cenario.barrasFalhas(:);
    nE = numel(bases);
    nF = numel(F);

    atribuidas = cell(nE, 1);
    for j = 1:nF
        [~, iEscolhida] = min(T_min(bases, F(j)));   % min devolve o 1o indice no empate
        atribuidas{iEscolhida}(end+1) = j;
    end

    rotas = cell(nE, 1);
    for i = 1:nE
        restantes = atribuidas{i};
        p = bases(i);
        seq = [];
        while ~isempty(restantes)
            [~, k] = min(T_min(p, F(restantes)));
            j = restantes(k);
            seq(end+1) = j; %#ok<AGROW>
            p = F(j);
            restantes(k) = [];
        end
        rotas{i} = seq;
    end
end
