function cenario = cenario_teste()
% CENARIO_TESTE Define o cenário sintético inicial da dissertação.
%
% Os valores de falhas, prioridades e tempos de reparo são
% dados de teste e poderão ser alterados em experimentos futuros.

    % Quantidade de equipes
    cenario.numeroEquipes = 3;

    % Barramentos iniciais das equipes
    cenario.basesEquipes = [1; 12; 25];

    % Barramentos onde ocorreram falhas
    cenario.barrasFalhas = [6; 10; 18; 25; 30];

    % Peso de prioridade de cada falha
    cenario.prioridades = [3; 1; 3; 2; 1];

    % Tempo estimado de reparo de cada falha, em minutos
    cenario.tempoReparoMin = [20; 15; 30; 20; 10];

    % Velocidade média de deslocamento, em km/h
    cenario.velocidadeKmH = 30;

    % Parâmetros de ponderação da função objetivo
    % O termo de conclusão ponderada por prioridade (beta) é o objetivo
    % principal: ele é o próprio desfecho primário (TMP, Eq. 4.1).
    % O termo de deslocamento (alpha) atua apenas como critério de
    % desempate entre soluções de mesmo atraso ponderado, por isso alpha
    % é muito menor que beta. Com alpha = beta = 1 o modelo trocava
    % atendimento mais rápido de falhas críticas por menos quilômetros.
    cenario.alpha = 0.001;
    cenario.beta = 1;

    % Quantidade de falhas
    cenario.numeroFalhas = numel(cenario.barrasFalhas);

    % Validações básicas
    if numel(cenario.prioridades) ~= cenario.numeroFalhas
        error('Cada falha deve possuir uma prioridade.');
    end

    if numel(cenario.tempoReparoMin) ~= cenario.numeroFalhas
        error('Cada falha deve possuir um tempo de reparo.');
    end

    if any(cenario.prioridades <= 0)
        error('As prioridades devem ser positivas.');
    end

    if cenario.alpha < 0 || cenario.beta < 0 || cenario.alpha + cenario.beta <= 0
        error('alpha e beta devem ser nao negativos, com alpha + beta > 0.');
    end

    if any(cenario.tempoReparoMin < 0)
        error('Os tempos de reparo não podem ser negativos.');
    end

end