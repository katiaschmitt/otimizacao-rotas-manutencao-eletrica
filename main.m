
clc;
clear;
close all;

fprintf('=== DISSERTACAO: ROTAS DE MANUTENCAO ===\n\n');

% Configurar caminhos do projeto
cd(fileparts(mfilename('fullpath')));
addpath('Funcoes');
addpath('Dados');

% 1. Carregar a rede IEEE 33-bus
mpc = case33bw;

fprintf('Rede IEEE 33-bus carregada.\n');
fprintf('Barramentos: %d\n', size(mpc.bus, 1));
fprintf('Ramos ativos: %d\n\n', sum(mpc.branch(:,11) == 1));

% 2. Comprimentos dos ramos ativos (km), centralizados em Dados/comprimentosRamos.m
comprimentosKm = comprimentosRamos();

% 3. Calcular distâncias entre os barramentos
[D_km, G] = calcularDistancias(mpc, comprimentosKm);

% 4. Carregar o cenário
cenario = cenario_teste();

% 5. Calcular tempos de deslocamento
T_min = calcularTempos(D_km, cenario.velocidadeKmH);

% 6. Validar os dados
assert(size(D_km,1) == 33 && size(D_km,2) == 33, ...
    'A matriz de distancias deve ser 33 x 33.');

assert(numel(comprimentosKm) == sum(mpc.branch(:,11) == 1), ...
    'Quantidade de comprimentos incompatível com os ramos ativos.');

assert(all(cenario.basesEquipes >= 1 & cenario.basesEquipes <= 33), ...
    'Existe base de equipe fora da rede.');

assert(all(cenario.barrasFalhas >= 1 & cenario.barrasFalhas <= 33), ...
    'Existe falha fora da rede.');

fprintf('Matriz de distancias: %d x %d\n', size(D_km));
fprintf('Matriz de tempos: %d x %d\n', size(T_min));
fprintf('Equipes: %d\n', cenario.numeroEquipes);
fprintf('Falhas: %d\n', cenario.numeroFalhas);
fprintf('Tempo entre barras 1 e 33: %.2f minutos\n', T_min(1,33));

fprintf('\nIntegracao dos dados concluida.\n');
