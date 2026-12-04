%% PASSO 15 - RESOLVER MODELO COM GUROBI

fprintf('\n=== RESOLUCAO DO MODELO ===\n');

% Configuracoes do solver
opcoes = sdpsettings('solver', 'gurobi', 'verbose', 1);

% Resolver o modelo
resultado = optimize(restricoes, Z, opcoes);

% Verificar se a otimizacao foi bem-sucedida
if resultado.problem ~= 0
    error('Falha na otimizacao: %s', resultado.info);
end

% Verificar resultado
fprintf('\n=== RESULTADO DA OTIMIZACAO ===\n');

fprintf('Codigo de retorno: %d\n', resultado.problem);
fprintf('Mensagem: %s\n', resultado.info);