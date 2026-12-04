
%% PASSO 12 - RESTRICAO 5: PRECEDENCIA TEMPORAL
fprintf('\n=== RESTRICAO 5: PRECEDENCIA TEMPORAL ===\n');

C5 = [];

for i = 1:nEquipes
    for j = 1:nFalhas
        for k = 1:nFalhas

            if j ~= k

                % Indices locais: no 1 = base; nos 2 a 6 = falhas
                noJ = j + 1;
                noK = k + 1;

                % Tempo de deslocamento da falha j ate a falha k
                deslocamento = temposPorEquipe(i, noJ, noK);

                % Restricao de precedencia temporal
                C5 = [C5, ...
                    s(k) >= s(j) + temposReparo(j) + deslocamento ...
                    - M * (1 - x(i, noJ, noK))];

            end
        end
    end
end

fprintf('Restricao 5 adicionada com sucesso.\n');
fprintf('Quantidade de equacoes: %d\n', length(C5));
