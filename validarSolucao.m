%% VALIDACAO MATEMATICA DA SOLUCAO

fprintf('\n========================================\n');
fprintf('      VALIDACAO MATEMATICA DA SOLUCAO\n');
fprintf('========================================\n');

% Recuperar valores encontrados pelo Gurobi
xSolucao = value(x);
ySolucao = value(y);
sSolucao = value(s);
objetivoSolucao = value(Z);

tolerancia = 1e-5;

%% 1. INTEGRALIDADE DAS VARIAVEIS BINARIAS

erroX = max(abs(xSolucao(:) - round(xSolucao(:))));
erroY = max(abs(ySolucao(:) - round(ySolucao(:))));

fprintf('\n1. INTEGRALIDADE DAS VARIAVEIS\n');
fprintf('Erro maximo de x: %.10f\n', erroX);
fprintf('Erro maximo de y: %.10f\n', erroY);

%% 2. RESTRICAO 1 - CADA FALHA DEVE SER ATENDIDA UMA VEZ

erroR1 = 0;

for j = 1:nFalhas
    totalAtendimentos = 0;
    noFalha = j + 1;

    for i = 1:nEquipes

        for k = 1:nNos
            if k ~= noFalha
                totalAtendimentos = totalAtendimentos + ...
                    xSolucao(i,noFalha,k);
            end
        end
    end

    erroR1 = max(erroR1, abs(totalAtendimentos - 1));
end

fprintf('\n2. RESTRICAO 1 - ATENDIMENTO EXCLUSIVO\n');
fprintf('Maior erro: %.10f\n', erroR1);

%% 3. RESTRICAO 2 - CONSERVACAO DE FLUXO

erroR2 = 0;

for i = 1:nEquipes
    for j = 1:nFalhas

        noFalha = j + 1;
        entradas = 0;
        saidas = 0;

        for k = 1:nNos
            if k ~= noFalha
                entradas = entradas + xSolucao(i,k,noFalha);
                saidas = saidas + xSolucao(i,noFalha,k);
            end
        end

        erroR2 = max(erroR2, abs(entradas - saidas));
    end
end

fprintf('\n3. RESTRICAO 2 - CONSERVACAO DE FLUXO\n');
fprintf('Maior erro: %.10f\n', erroR2);

%% 4. RESTRICAO 3 - SAIDA DA BASE

erroR3 = 0;

for i = 1:nEquipes

    saidasBase = 0;

    for k = 2:nNos
        saidasBase = saidasBase + xSolucao(i,1,k);
    end

    erroR3 = max(erroR3, max(0, saidasBase - 1));
end

fprintf('\n4. RESTRICAO 3 - SAIDA DA BASE\n');
fprintf('Maior violacao: %.10f\n', erroR3);

%% 5. RESTRICAO 4 - VINCULO ENTRE ALOCACAO E ROTA

erroR4 = 0;

for i = 1:nEquipes
    for j = 1:nFalhas

        noFalha = j + 1;
        saidasFalha = 0;

        for k = 1:nNos
            if k ~= noFalha
                saidasFalha = saidasFalha + ...
                    xSolucao(i,noFalha,k);
            end
        end

        erroR4 = max(erroR4, ...
            abs(ySolucao(i,j) - saidasFalha));
    end
end

fprintf('\n5. RESTRICAO 4 - VINCULO ENTRE ALOCACAO E ROTA\n');
fprintf('Maior erro: %.10f\n', erroR4);

%% 6. RESTRICAO 5 - PRECEDENCIA TEMPORAL

erroR5 = 0;

for i = 1:nEquipes
    for j = 1:nFalhas
        for k = 1:nFalhas

            if j ~= k

                noJ = j + 1;
                noK = k + 1;

                deslocamento = temposPorEquipe(i,noJ,noK);

                ladoDireito = sSolucao(j) + ...
                    temposReparo(j) + deslocamento - ...
                    M * (1 - xSolucao(i,noJ,noK));

                erroR5 = max(erroR5, ...
                    max(0, ladoDireito - sSolucao(k)));

            end
        end
    end
end

fprintf('\n6. RESTRICAO 5 - PRECEDENCIA TEMPORAL\n');
fprintf('Maior violacao: %.10f\n', erroR5);

%% 7. RESTRICAO 6 - TEMPO DE DESLOCAMENTO DA BASE

erroR6 = 0;

for i = 1:nEquipes
    for j = 1:nFalhas

        noFalha = j + 1;

        deslocamentoBase = temposPorEquipe(i,1,noFalha);

        ladoDireito = deslocamentoBase - ...
            M * (1 - xSolucao(i,1,noFalha));

        erroR6 = max(erroR6, ...
            max(0, ladoDireito - sSolucao(j)));

    end
end

fprintf('\n7. RESTRICAO 6 - TEMPO DE DESLOCAMENTO DA BASE\n');
fprintf('Maior violacao: %.10f\n', erroR6);

%% 8. RESTRICAO 7 - NAO NEGATIVIDADE

erroR7 = max(0, -min(sSolucao));

fprintf('\n8. RESTRICAO 7 - NAO NEGATIVIDADE\n');
fprintf('Maior violacao: %.10f\n', erroR7);

%% 9. DIAGONAL DE X

erroDiagonal = 0;

for i = 1:nEquipes
    for j = 1:nNos
        erroDiagonal = max(erroDiagonal, ...
            abs(xSolucao(i,j,j)));
    end
end

fprintf('\n9. DIAGONAL DE X\n');
fprintf('Maior erro: %.10f\n', erroDiagonal);



%% 10. CONECTIVIDADE DAS ROTAS

erroConectividade = 0;

fprintf('\n10. CONECTIVIDADE DAS ROTAS\n');

% Interpretar os arcos selecionados
xBinario = round(xSolucao);
yBinario = round(ySolucao);

for i = 1:nEquipes

    % Indicador individual para cada equipe
    conectividadeEquipeOK = true;

    % A base corresponde ao no local 1
    alcancados = false(1, nNos);
    alcancados(1) = true;

    mudou = true;

    % Percorrer os arcos a partir da base
    while mudou

        mudou = false;

        for origem = 1:nNos

            if alcancados(origem)

                for destino = 1:nNos

                    if xBinario(i, origem, destino) == 1 && ...
                            ~alcancados(destino)

                        alcancados(destino) = true;
                        mudou = true;

                    end
                end
            end
        end
    end

    % Verificar se todas as falhas atribuidas a equipe
    % sao alcancaveis a partir da base
    for j = 1:nFalhas

        if yBinario(i,j) == 1

            noFalha = j + 1;

            if ~alcancados(noFalha)
                conectividadeEquipeOK = false;
            end
        end
    end

    % Verificar se todos os arcos selecionados pertencem
    % a parte da rota conectada a base
    for origem = 1:nNos
        for destino = 1:nNos

            if xBinario(i, origem, destino) == 1

                if ~alcancados(origem) || ...
                        ~alcancados(destino)

                    conectividadeEquipeOK = false;

                end
            end
        end
    end

    % Exibir resultado individual da equipe
    fprintf('Equipe %d: ', i);

    if conectividadeEquipeOK
        fprintf('Todas as falhas e arcos estao conectados a base.\n');
    else
        fprintf('Foi identificada uma falha de conectividade.\n');
        erroConectividade = 1;
    end

end

fprintf('Resultado da conectividade: %d\n', erroConectividade);

%% 11. RECALCULAR A FUNCAO OBJETIVO

objetivoDeslocamentoCalculado = 0;

for i = 1:nEquipes
    for j = 1:nNos
        for k = 1:nNos

            if j ~= k
                objetivoDeslocamentoCalculado = ...
                    objetivoDeslocamentoCalculado + ...
                    temposPorEquipe(i,j,k) * xSolucao(i,j,k);
            end

        end
    end
end

objetivoPrioridadeCalculado = 0;

for j = 1:nFalhas
    objetivoPrioridadeCalculado = ...
        objetivoPrioridadeCalculado + ...
        prioridades(j) * (sSolucao(j) + temposReparo(j));
end

objetivoRecalculado = alpha * objetivoDeslocamentoCalculado + ...
    beta * objetivoPrioridadeCalculado;

erroObjetivo = abs(objetivoSolucao - objetivoRecalculado);

fprintf('\n11. VALIDACAO DA FUNCAO OBJETIVO\n');
fprintf('Componente de deslocamento: %.4f\n', ...
    objetivoDeslocamentoCalculado);
fprintf('Componente de prioridade: %.4f\n', ...
    objetivoPrioridadeCalculado);
fprintf('Objetivo do Gurobi: %.4f\n', objetivoSolucao);
fprintf('Objetivo recalculado: %.4f\n', objetivoRecalculado);
fprintf('Diferenca: %.10f\n', erroObjetivo);

%% 12. RESULTADO GERAL

maiorErro = max([erroX, erroY, erroR1, erroR2, ...
    erroR3, erroR4, erroR5, erroR6, ...
    erroR7, erroDiagonal, erroConectividade, ...
    erroObjetivo]);

fprintf('\n========================================\n');
fprintf('          RESULTADO DA VALIDACAO\n');
fprintf('========================================\n');

if maiorErro <= tolerancia
    fprintf('SUCESSO: Todas as verificacoes passaram.\n');
    fprintf('Maior erro encontrado: %.10f\n', maiorErro);
else
    fprintf('ATENCAO: Foram encontradas violacoes.\n');
    fprintf('Maior erro encontrado: %.10f\n', maiorErro);
end
