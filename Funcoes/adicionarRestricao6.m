
%% PASSO 13 - RESTRICAO 6: TEMPO DE DESLOCAMENTO DA BASE
fprintf('\n=== RESTRICAO 6: TEMPO DE DESLOCAMENTO DA BASE ===\n');

C6 = [];

for i = 1:nEquipes
    for j = 1:nFalhas

        % No 1 representa a base da equipe
        % Nos 2 a 6 representam as falhas
        noFalha = j + 1;

        % Tempo de deslocamento da base ate a falha
        deslocamentoBase = temposPorEquipe(i, 1, noFalha);

        % Restricao de tempo minimo para iniciar o atendimento
        C6 = [C6, ...
            s(j) >= deslocamentoBase ...
            - M * (1 - x(i, 1, noFalha))];

    end
end

fprintf('Restricao 6 adicionada com sucesso.\n');
fprintf('Quantidade de equacoes: %d\n', length(C6));
