
%% EXPORTAR RESULTADO PARA A ANIMACAO
% Executar depois de executarModelo.m (usa cenario, comprimentosKm,
% x, Z, nEquipes, nNos e nFalhas que ja estao no workspace).
% Gera resultado_animacao.json, que pode ser carregado na pagina animada.

fprintf('\n=== EXPORTACAO PARA ANIMACAO ===\n');

xSol = value(x);

% Reconstruir a sequencia de falhas de cada equipe a partir de x
rotas = cell(nEquipes, 1);

for i = 1:nEquipes

    seq = [];
    noAtual = 1;              % no 1 = base da equipe

    for etapa = 1:nNos
        proximo = find(squeeze(xSol(i, noAtual, :)) > 0.5, 1);

        if isempty(proximo) || proximo == 1
            break;
        end

        seq(end+1) = proximo - 1;   %#ok<AGROW> numero da falha
        noAtual = proximo;
    end

    rotas{i} = seq;
end

% Montar a estrutura no formato esperado pela pagina
res.basesEquipes   = cenario.basesEquipes(:)';
res.barrasFalhas   = cenario.barrasFalhas(:)';
res.prioridades    = cenario.prioridades(:)';
res.tempoReparoMin = cenario.tempoReparoMin(:)';
res.velocidadeKmH  = cenario.velocidadeKmH;
res.alpha          = cenario.alpha;
res.beta           = cenario.beta;
res.comprimentosKm = comprimentosKm(:)';
res.milp.rotas     = rotas;
res.milp.Z         = value(Z);

arquivo = fullfile(pwd, 'resultado_animacao.json');
fid = fopen(arquivo, 'w');
fwrite(fid, jsonencode(res, 'PrettyPrint', true), 'char');
fclose(fid);

for i = 1:nEquipes
    fprintf('Equipe %d: falhas %s\n', i, mat2str(rotas{i}));
end
fprintf('Z = %.2f\n', value(Z));
fprintf('Arquivo gerado: %s\n', arquivo);
