function m = avaliarRotas(rotas, cenario, T_min)
% AVALIARROTAS Calcula os indicadores da Secao 4.2.7 para um conjunto de rotas.
%
% A mesma funcao avalia o MILP, as heuristicas e as ablacoes, sempre com
% as prioridades REAIS do cenario, garantindo comparacao justa.
%
% Saida m:
%   .TMP              tempo medio ponderado por prioridade (desfecho primario)
%   .tempoMedio       tempo medio de conclusao nao ponderado
%   .tempoMaximo      maior instante de conclusao
%   .deslocamentoMin  tempo total de deslocamento, incluindo retorno (min)
%   .distanciaKm      distancia total percorrida (km)
%   .balanceamento    diferenca entre a equipe mais e a menos ocupada (min)
%   .termoPrioridade  soma de w_j (s_j + tau_j)
%   .Z                alpha*deslocamento + beta*termoPrioridade
%   .inicio, .conclusao  vetores por falha (min)

    bases = cenario.basesEquipes(:);
    F = cenario.barrasFalhas(:);
    w = cenario.prioridades(:);
    tau = cenario.tempoReparoMin(:);
    nF = numel(F);

    inicio = nan(nF, 1);
    deslocamento = 0;
    ocupacao = zeros(numel(bases), 1);

    for i = 1:numel(bases)
        t = 0;
        p = bases(i);
        for j = rotas{i}(:)'
            d = T_min(p, F(j));
            t = t + d;
            deslocamento = deslocamento + d;
            if ~isnan(inicio(j))
                error('avaliarRotas:duplicada', 'Falha %d atendida duas vezes.', j);
            end
            inicio(j) = t;
            t = t + tau(j);
            p = F(j);
        end
        if ~isempty(rotas{i})
            retorno = T_min(p, bases(i));
            deslocamento = deslocamento + retorno;
            t = t + retorno;
        end
        ocupacao(i) = t;
    end

    if any(isnan(inicio))
        error('avaliarRotas:faltante', 'Ha falhas sem atendimento.');
    end

    conclusao = inicio + tau;
    m.TMP = sum(w .* conclusao) / sum(w);
    m.tempoMedio = mean(conclusao);
    m.tempoMaximo = max(conclusao);
    m.deslocamentoMin = deslocamento;
    m.distanciaKm = deslocamento * cenario.velocidadeKmH / 60;
    m.balanceamento = max(ocupacao) - min(ocupacao);
    m.termoPrioridade = sum(w .* conclusao);
    m.Z = cenario.alpha * deslocamento + cenario.beta * m.termoPrioridade;
    m.inicio = inicio;
    m.conclusao = conclusao;
end
