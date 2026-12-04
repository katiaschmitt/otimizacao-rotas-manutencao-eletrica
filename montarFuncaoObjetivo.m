
%% PASSO 15 - FUNCAO OBJETIVO
fprintf('\n=== FUNCAO OBJETIVO ===\n');

% Inicializar os componentes da funcao objetivo
objetivoDeslocamento = 0;
objetivoPrioridade = 0;

% ---------------------------------------------------------
% COMPONENTE 1: TEMPO TOTAL DE DESLOCAMENTO
% ---------------------------------------------------------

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

% ---------------------------------------------------------
% COMPONENTE 2: TEMPO DE CONCLUSAO PONDERADO PELA PRIORIDADE
% ---------------------------------------------------------

for j = 1:nFalhas

    objetivoPrioridade = objetivoPrioridade ...
        + prioridades(j) * (s(j) + temposReparo(j));

end

% ---------------------------------------------------------
% FUNCAO OBJETIVO COMPLETA
% ---------------------------------------------------------

Z = alpha * objetivoDeslocamento ...
    + beta * objetivoPrioridade;

fprintf('Funcao objetivo montada com sucesso.\n');
fprintf('Componente de deslocamento preparado.\n');
fprintf('Componente de prioridade preparado.\n');
fprintf('Funcao objetivo pronta para o solver.\n');
