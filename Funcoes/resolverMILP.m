function [rotas, info] = resolverMILP(cenario, T_min, opcoes)
% RESOLVERMILP Monta e resolve o modelo MILP do Capitulo 5 para um cenario.
%
% Versao em funcao dos scripts declararVariaveis.m, adicionarRestricao1..7.m,
% calcularBigM.m e montarFuncaoObjetivo.m, para permitir a execucao em lote
% dos experimentos (mesmas restricoes, mesma funcao objetivo).
%
% Entradas:
%   cenario - estrutura de cenario_teste.m ou gerarInstancia.m
%   T_min   - matriz 33 x 33 de tempos de deslocamento (min)
%   opcoes  - (opcional) .tempoLimite (s, padrao 300), .verbose (padrao 0)
%
% Saidas:
%   rotas - cell nEquipes x 1; rotas{i} = sequencia de falhas da equipe i
%   info  - .Z, .inicio (s_j), .status, .mensagem, .tempoSolver (s)

    if nargin < 3, opcoes = struct(); end
    if ~isfield(opcoes, 'tempoLimite'), opcoes.tempoLimite = 300; end
    if ~isfield(opcoes, 'verbose'), opcoes.verbose = 0; end

    bases = cenario.basesEquipes(:);
    barrasFalhas = cenario.barrasFalhas(:);
    prioridades = cenario.prioridades(:);
    temposReparo = cenario.tempoReparoMin(:);
    alpha = cenario.alpha;
    beta = cenario.beta;

    nEquipes = numel(bases);
    nFalhas = numel(barrasFalhas);
    nNos = nFalhas + 1;                 % no 1 = base; nos 2..nNos = falhas

    % Tempos locais de cada equipe (mesma estrutura de prepararEstruturaVariaveis.m)
    temposPorEquipe = zeros(nEquipes, nNos, nNos);
    for i = 1:nEquipes
        barras = [bases(i); barrasFalhas];
        temposPorEquipe(i, :, :) = T_min(barras, barras);
    end

    % Big-M (mesma regra de calcularBigM.m)
    M = sum(temposReparo) + max(temposReparo) ...
        + (nFalhas + 1) * max(temposPorEquipe(:));

    % Variaveis de decisao
    x = binvar(nEquipes, nNos, nNos, 'full');
    y = binvar(nEquipes, nFalhas, 'full');
    s = sdpvar(nFalhas, 1);

    C = [];

    % Diagonal: nenhum arco de um no para ele mesmo
    for i = 1:nEquipes
        for j = 1:nNos
            C = [C, x(i,j,j) == 0];
        end
    end

    for j = 1:nFalhas
        noJ = j + 1;
        % Restricao 1: atendimento exclusivo
        soma = 0;
        for i = 1:nEquipes
            for k = 1:nNos
                if k ~= noJ, soma = soma + x(i,noJ,k); end
            end
        end
        C = [C, soma == 1];
    end

    for i = 1:nEquipes
        % Restricao 3: saida da base no maximo uma vez
        saidasBase = 0;
        for k = 2:nNos
            saidasBase = saidasBase + x(i,1,k);
        end
        C = [C, saidasBase <= 1];

        for j = 1:nFalhas
            noJ = j + 1;
            entradas = 0;
            saidas = 0;
            for k = 1:nNos
                if k ~= noJ
                    entradas = entradas + x(i,k,noJ);
                    saidas = saidas + x(i,noJ,k);
                end
            end
            % Restricao 2: conservacao de fluxo
            C = [C, entradas == saidas];
            % Restricao 4: vinculo entre alocacao e rota
            C = [C, y(i,j) == saidas];
            % Restricao 6: inicio a partir da base
            C = [C, s(j) >= temposPorEquipe(i,1,noJ) - M*(1 - x(i,1,noJ))];

            % Restricao 5: precedencia temporal
            for k = 1:nFalhas
                if k ~= j
                    noK = k + 1;
                    C = [C, s(k) >= s(j) + temposReparo(j) ...
                        + temposPorEquipe(i,noJ,noK) - M*(1 - x(i,noJ,noK))];
                end
            end
        end
    end

    % Restricao 7: dominio
    C = [C, s >= 0];

    % Funcao objetivo (Eq. 5.1)
    objetivoDeslocamento = 0;
    for i = 1:nEquipes
        for j = 1:nNos
            for k = 1:nNos
                if j ~= k
                    objetivoDeslocamento = objetivoDeslocamento ...
                        + temposPorEquipe(i,j,k) * x(i,j,k);
                end
            end
        end
    end
    objetivoPrioridade = sum(prioridades .* (s + temposReparo));
    Z = alpha * objetivoDeslocamento + beta * objetivoPrioridade;

    configuracoes = sdpsettings('solver', 'gurobi', ...
        'verbose', opcoes.verbose, ...
        'gurobi.TimeLimit', opcoes.tempoLimite);

    resultado = optimize(C, Z, configuracoes);

    info.status = resultado.problem;
    info.mensagem = yalmiperror(resultado.problem);
    info.tempoSolver = resultado.solvertime;

    if resultado.problem ~= 0 && resultado.problem ~= 3
        % 3 = limite de tempo/iteracoes: ainda pode haver solucao viavel
        error('resolverMILP:falha', 'Solver nao encontrou solucao: %s', ...
            info.mensagem);
    end

    info.Z = value(Z);
    info.inicio = value(s);

    % Extrair a sequencia de cada equipe a partir de x
    xSol = value(x);
    rotas = cell(nEquipes, 1);
    for i = 1:nEquipes
        seq = [];
        noAtual = 1;
        for etapa = 1:nNos
            proximo = find(squeeze(xSol(i, noAtual, :)) > 0.5, 1);
            if isempty(proximo) || proximo == 1
                break;
            end
            seq(end+1) = proximo - 1; %#ok<AGROW>
            noAtual = proximo;
        end
        rotas{i} = seq;
    end
end
