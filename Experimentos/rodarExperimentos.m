%% RODAR EXPERIMENTOS (Secao 4.2.7)
% Desenho pareado: para cada tamanho de cenario sao geradas instancias com
% semente registrada, e TODAS as configuracoes rodam sobre as MESMAS
% instancias. Toda solucao e avaliada por avaliarRotas com as prioridades
% reais, inclusive as ablacoes.
%
% Configuracoes:
%   1 MILP              - modelo de referencia (alpha pequeno, beta = 1)
%   2 Despacho indep.   - Algoritmo 1
%   3 Nearest-first     - Algoritmo 2
%   4 Priority-first    - Algoritmo 3
%   5 MILP w uniforme   - ablacao: w_j = 1 na otimizacao (isola a priorizacao)
%   6 MILP beta = 0     - ablacao: so o deslocamento (isola o termo temporal)
%
% Saidas em Experimentos/Resultados:
%   resultados.csv            uma linha por instancia x configuracao
%   resumo.csv                medias por tamanho x configuracao
%   comparacao_pareada.csv    MILP contra cada outra configuracao
%   sensibilidade_alpha.csv   efeito de alpha/beta nos dois termos de Z
%   sensibilidade_comprimentos.csv  robustez a comprimentos +-20%

clc; clear;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'Funcoes'), fullfile(raiz, 'Dados'));
pastaSaida = fullfile(raiz, 'Experimentos', 'Resultados');
if ~exist(pastaSaida, 'dir'), mkdir(pastaSaida); end

% ---------------- Parametros do experimento ----------------
tamanhos     = [5 8 10];     % numero de falhas por cenario
nInstancias  = 30;           % instancias por tamanho
opcoes.tempoLimite = 300;    % s por resolucao no Gurobi
opcoes.verbose = 0;

base = cenario_teste();
comprimentos = comprimentosRamos();
T_min = calcularTemposRede(base, comprimentos);

nomes = {'MILP', 'Despacho independente', 'Nearest-first', ...
         'Priority-first', 'MILP w uniforme', 'MILP beta = 0'};

% ---------------- Experimento principal ----------------
linhas = {};
for n = tamanhos
    for k = 1:nInstancias
        semente = 1000 * n + k;
        cen = gerarInstancia(semente, n, base);
        fprintf('n = %2d | instancia %2d/%d (semente %d)\n', n, k, nInstancias, semente);

        for c = 1:numel(nomes)
            [rotas, tSolver, status] = executarConfiguracao(c, cen, T_min, opcoes);
            m = avaliarRotas(rotas, cen, T_min);
            linhas(end+1, :) = {n, semente, nomes{c}, m.TMP, m.tempoMedio, ...
                m.tempoMaximo, m.distanciaKm, m.balanceamento, m.Z, ...
                tSolver, status}; %#ok<SAGROW>
        end
    end
end

resultados = cell2table(linhas, 'VariableNames', {'nFalhas', 'semente', ...
    'configuracao', 'TMP', 'tempoMedio', 'tempoMaximo', 'distanciaKm', ...
    'balanceamento', 'Z', 'tempoSolver', 'status'});
writetable(resultados, fullfile(pastaSaida, 'resultados.csv'));

resumo = groupsummary(resultados, {'nFalhas', 'configuracao'}, 'mean', ...
    {'TMP', 'tempoMedio', 'tempoMaximo', 'distanciaKm', 'balanceamento', 'tempoSolver'});
writetable(resumo, fullfile(pastaSaida, 'resumo.csv'));
disp(resumo);

% ---------------- Comparacao pareada (H1) ----------------
comp = {};
for n = tamanhos
    milp = resultados(resultados.nFalhas == n & strcmp(resultados.configuracao, 'MILP'), :);
    for c = 2:numel(nomes)
        outra = resultados(resultados.nFalhas == n & strcmp(resultados.configuracao, nomes{c}), :);
        assert(isequal(milp.semente, outra.semente));   % mesmo pareamento
        dif = outra.TMP - milp.TMP;                      % > 0: MILP melhor
        reducao = 100 * dif ./ outra.TMP;
        p = NaN;
        if any(abs(dif) > 1e-9)
            try
                p = signrank(milp.TMP, outra.TMP);       % Statistics Toolbox
            catch
            end
        end
        comp(end+1, :) = {n, nomes{c}, sum(dif > 1e-6), sum(abs(dif) <= 1e-6), ...
            sum(dif < -1e-6), mean(reducao), median(reducao), p}; %#ok<SAGROW>
    end
end
comparacao = cell2table(comp, 'VariableNames', {'nFalhas', 'contra', ...
    'MILPmelhor', 'empate', 'MILPpior', 'reducaoMediaTMP_pct', ...
    'reducaoMedianaTMP_pct', 'pWilcoxon'});
writetable(comparacao, fullfile(pastaSaida, 'comparacao_pareada.csv'));
disp(comparacao);

% ---------------- Sensibilidade a alpha (beta = 1) ----------------
alphas = [0 0.001 0.01 0.1 0.5 1 2];
cenSens = [{base}, arrayfun(@(k) gerarInstancia(8000 + k, 8, base), 1:10, ...
    'UniformOutput', false)];
sens = {};
for a = alphas
    for q = 1:numel(cenSens)
        cen = cenSens{q};
        cOtim = cen; cOtim.alpha = a; cOtim.beta = 1;
        rotas = resolverMILP(cOtim, T_min, opcoes);
        m = avaliarRotas(rotas, cen, T_min);
        sens(end+1, :) = {a, q - 1, m.TMP, m.deslocamentoMin, m.termoPrioridade}; %#ok<SAGROW>
    end
end
sensAlpha = cell2table(sens, 'VariableNames', {'alpha', 'instancia', ...
    'TMP', 'deslocamentoMin', 'termoPrioridade'});
writetable(sensAlpha, fullfile(pastaSaida, 'sensibilidade_alpha.csv'));
% instancia 0 = cenario_teste

% ---------------- Sensibilidade aos comprimentos (+-20%) ----------------
% Os comprimentos dos ramos sao sinteticos; aqui verifica-se se a conclusao
% (MILP x despacho independente) se mantem quando eles variam.
sensC = {};
for r = 1:20
    rng(500 + r, 'twister');
    fator = 0.8 + 0.4 * rand(size(comprimentos));
    Tp = calcularTemposRede(base, comprimentos .* fator);
    for q = 1:numel(cenSens)
        cen = cenSens{q};
        mM = avaliarRotas(resolverMILP(cen, Tp, opcoes), cen, Tp);
        mI = avaliarRotas(despachoIndependente(cen, Tp), cen, Tp);
        sensC(end+1, :) = {r, q - 1, mM.TMP, mI.TMP, ...
            100 * (mI.TMP - mM.TMP) / mI.TMP}; %#ok<SAGROW>
    end
end
sensComp = cell2table(sensC, 'VariableNames', {'perturbacao', 'instancia', ...
    'TMP_MILP', 'TMP_independente', 'reducao_pct'});
writetable(sensComp, fullfile(pastaSaida, 'sensibilidade_comprimentos.csv'));
fprintf('\nReducao media do TMP com comprimentos perturbados: %.1f%% (min %.1f%%)\n', ...
    mean(sensComp.reducao_pct), min(sensComp.reducao_pct));

fprintf('\nResultados salvos em %s\n', pastaSaida);

% ---------------------------------------------------------------------
function [rotas, tSolver, status] = executarConfiguracao(c, cen, T_min, opcoes)
    tSolver = 0; status = 0;
    switch c
        case 1   % MILP de referencia
            [rotas, info] = resolverMILP(cen, T_min, opcoes);
        case 2
            tic; rotas = despachoIndependente(cen, T_min); tSolver = toc; return;
        case 3
            tic; rotas = heuristicaGulosa(cen, T_min, 'nearest'); tSolver = toc; return;
        case 4
            tic; rotas = heuristicaGulosa(cen, T_min, 'priority'); tSolver = toc; return;
        case 5   % ablacao: prioridade uniforme na otimizacao
            c5 = cen; c5.prioridades = ones(size(cen.prioridades));
            [rotas, info] = resolverMILP(c5, T_min, opcoes);
        case 6   % ablacao: apenas deslocamento
            c6 = cen; c6.alpha = 1; c6.beta = 0;
            [rotas, info] = resolverMILP(c6, T_min, opcoes);
    end
    tSolver = info.tempoSolver;
    status = info.status;
end
