function T_min = calcularTemposRede(cenario, comprimentosKm)
% CALCULARTEMPOSREDE Atalho para obter a matriz de tempos (min) do IEEE 33.
% Equivale aos passos 1, 3 e 5 do main.m.
    mpc = case33bw;
    D_km = calcularDistancias(mpc, comprimentosKm);
    T_min = calcularTempos(D_km, cenario.velocidadeKmH);
end
