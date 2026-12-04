
function [D_km, G] = calcularDistancias(mpc, comprimentosKm)
% CALCULARDISTANCIAS Calcula as menores distancias entre barramentos.
%
% Entradas:
%   mpc             - estrutura do caso MATPOWER
%   comprimentosKm  - vetor com o comprimento, em km, de cada
%                     ramo ativo, na mesma ordem do MATPOWER.
%
% Saidas:
%   D_km            - matriz de menores distancias entre barramentos (km)
%   G               - grafo ponderado da rede

    % Selecionar somente os ramos ativos do MATPOWER
    ativos = mpc.branch(:, 11) == 1;

    origem = mpc.branch(ativos, 1);
    destino = mpc.branch(ativos, 2);

    % Garantir que os comprimentos estejam em formato de coluna
    comprimentosKm = comprimentosKm(:);

    % Validar a quantidade de comprimentos
    if numel(comprimentosKm) ~= numel(origem)
        error(['A quantidade de comprimentos deve ser igual ', ...
               'ao numero de ramos ativos do MATPOWER.']);
    end

    % Validar os valores dos comprimentos
    if any(~isfinite(comprimentosKm)) || any(comprimentosKm <= 0)
        error('Todos os comprimentos devem ser positivos e finitos.');
    end

    % Construir o grafo ponderado da rede
    numeroBarras = size(mpc.bus, 1);

    G = graph(origem, destino, comprimentosKm, numeroBarras);

    % Calcular as menores distancias entre todos os pares de barras
    D_km = distances(G);

end
