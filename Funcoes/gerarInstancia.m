function cenario = gerarInstancia(semente, nFalhas, base)
% GERARINSTANCIA Gera um cenario sintetico reprodutivel a partir de uma semente.
%
%   cenario = gerarInstancia(semente, nFalhas)
%   cenario = gerarInstancia(semente, nFalhas, cenarioBase)
%
% Mantem as equipes, a velocidade e os pesos alpha/beta do cenario base
% (padrao: cenario_teste) e sorteia:
%   - barras das falhas: distintas, entre 2 e 33, fora das bases;
%   - prioridades w_j em {1, 2, 3};
%   - tempos de reparo tau_j inteiros entre 10 e 40 min.
% A semente fica registrada em cenario.semente.

    if nargin < 3, base = cenario_teste(); end

    estadoAnterior = rng;
    rng(semente, 'twister');

    candidatas = setdiff(2:33, base.basesEquipes(:)');
    if nFalhas > numel(candidatas)
        error('Ha apenas %d barras disponiveis para falhas.', numel(candidatas));
    end

    cenario = base;
    cenario.barrasFalhas = candidatas(randperm(numel(candidatas), nFalhas))';
    cenario.prioridades = randi([1 3], nFalhas, 1);
    cenario.tempoReparoMin = randi([10 40], nFalhas, 1);
    cenario.numeroFalhas = nFalhas;
    cenario.semente = semente;

    rng(estadoAnterior);
end
