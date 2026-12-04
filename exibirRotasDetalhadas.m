%% APRESENTACAO DETALHADA DAS ROTAS

fprintf('\n========================================\n');
fprintf('       ROTAS DETALHADAS DAS EQUIPES\n');
fprintf('========================================\n');

xSolucao = value(x);
sSolucao = value(s);

for i = 1:nEquipes

    fprintf('\n----------------------------------------\n');
    fprintf('EQUIPE %d\n', i);
    fprintf('Base: Barramento %d\n', bases(i));
    fprintf('----------------------------------------\n');

    noAtual = 1;
    totalDeslocamento = 0;
    totalReparo = 0;

    fprintf('\nSEQUENCIA DA ROTA:\n');

    fprintf('BASE: Barramento %d\n', ...
        barramentosEquipes(i,1));

    for etapa = 1:nNos

        % Encontrar o proximo no da rota
        proximosNos = find(xSolucao(i,noAtual,:) > 0.5);

        if isempty(proximosNos)
            break;
        end

        proximoNo = proximosNos(1);

        % Identificar o destino
        if proximoNo == 1
            descricaoDestino = sprintf( ...
                'BASE (Barramento %d)', bases(i));
        else
            numeroFalha = proximoNo - 1;

            descricaoDestino = sprintf( ...
                'FALHA %d (Barramento %d)', ...
                numeroFalha, barrasFalhas(numeroFalha));
        end

        % Calcular tempo do deslocamento
        tempoDeslocamento = ...
            temposPorEquipe(i,noAtual,proximoNo);

        totalDeslocamento = totalDeslocamento + ...
            tempoDeslocamento;

        fprintf('\n  -> %s\n', descricaoDestino);
        fprintf('     Tempo de deslocamento: %.2f min\n', ...
            tempoDeslocamento);

        % Se chegou a uma falha, apresentar atendimento
        if proximoNo ~= 1

            numeroFalha = proximoNo - 1;

            inicioAtendimento = sSolucao(numeroFalha);

            fimAtendimento = inicioAtendimento + ...
                temposReparo(numeroFalha);

            totalReparo = totalReparo + ...
                temposReparo(numeroFalha);

            fprintf('     Inicio do atendimento: %.2f min\n', ...
                inicioAtendimento);

            fprintf('     Tempo de reparo: %.2f min\n', ...
                temposReparo(numeroFalha));

            fprintf('     Conclusao do atendimento: %.2f min\n', ...
                fimAtendimento);

        end

        % Encerrar quando retornar a base
        if proximoNo == 1
            break;
        end

        noAtual = proximoNo;

    end

    fprintf('\nRESUMO DA EQUIPE %d:\n', i);
    fprintf('Total de deslocamento: %.2f min\n', ...
        totalDeslocamento);
    fprintf('Total de reparo: %.2f min\n', ...
        totalReparo);

end

fprintf('\n========================================\n');
fprintf('       FIM DA APRESENTACAO\n');
fprintf('========================================\n');