function T_min = calcularTempos(D_km, velocidadeKmH)
% CALCULARTEMPOS Converte distancias em tempos de deslocamento.
%
% Entradas:
%   D_km          - matriz de distancias em quilometros
%   velocidadeKmH - velocidade media em km/h
%
% Saida:
%   T_min         - matriz de tempos em minutos

    if ~isscalar(velocidadeKmH) || ...
       ~isfinite(velocidadeKmH) || velocidadeKmH <= 0
        error('A velocidade deve ser um valor positivo e finito.');
    end

    if ~ismatrix(D_km) || ...
       size(D_km,1) ~= size(D_km,2) || ...
       any(~isfinite(D_km(:))) || any(D_km(:) < 0)
        error('D_km deve ser uma matriz quadrada com distancias validas.');
    end

    T_min = (D_km / velocidadeKmH) * 60;

end