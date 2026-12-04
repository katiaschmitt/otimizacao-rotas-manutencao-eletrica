%% EXECUCAO COMPLETA DO MODELO

clc;
clear;

fprintf('\n=== INICIANDO EXECUCAO DO MODELO ===\n');

% 1. Carregar rede e dados do cenario
main;

% 2. Preparar dados
prepararDadosModelo;
prepararPontosRoteamento;
prepararEstruturaVariaveis;

% 3. Declarar variaveis
declararVariaveis;

% 4. Adicionar restricoes
adicionarRestricao1;
adicionarRestricao2;
adicionarRestricao3;
adicionarRestricao4;

% 5. Calcular Big-M e adicionar restricoes temporais
calcularBigM;
adicionarRestricao5;
adicionarRestricao6;
adicionarRestricao7;

% 6. Montar funcao objetivo
montarFuncaoObjetivo;

% 7. Reunir restricoes
montarModelo;

% 8. Resolver modelo
resolverModelo;