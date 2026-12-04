mpc = case33bw;

% Selecionar os ramos ativos
ativos = mpc.branch(:, 11) == 1;

% Extrair os barramentos de origem e destino
origem = mpc.branch(ativos, 1);
destino = mpc.branch(ativos, 2);

% Conferir a quantidade de ramos ativos
fprintf('Barramentos: %d\n', size(mpc.bus, 1));
fprintf('Ramos ativos: %d\n', sum(ativos));

% Exibir os ramos na ordem do MATPOWER
disp([origem destino])