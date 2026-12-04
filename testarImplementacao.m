%% TESTAR IMPLEMENTACAO
% Confere o MILP, as heuristicas e a avaliacao no cenario_teste contra
% valores calculados de forma independente (enumeracao exaustiva de todas
% as alocacoes e sequencias possiveis). Rodar antes dos experimentos.

clc; clear;
raiz = fileparts(mfilename('fullpath'));
addpath(fullfile(raiz, 'Funcoes'), fullfile(raiz, 'Dados'));

cenario = cenario_teste();
T_min = calcularTemposRede(cenario, comprimentosRamos());
ok = true;

fprintf('=== TESTE DA IMPLEMENTACAO (cenario_teste) ===\n\n');

% 1. Heuristicas (rotas e TMP esperados)
R = despachoIndependente(cenario, T_min);
ok = conferir('Despacho independente', R, {[1 5]; [2 3]; 4}, ...
    avaliarRotas(R, cenario, T_min).TMP, 70.97) && ok;

R = heuristicaGulosa(cenario, T_min, 'nearest');
ok = conferir('Nearest-first', R, {1; [2 3]; [4 5]}, ...
    avaliarRotas(R, cenario, T_min).TMP, 71.90) && ok;

R = heuristicaGulosa(cenario, T_min, 'priority');
ok = conferir('Priority-first', R, {[1 2]; 3; [4 5]}, ...
    avaliarRotas(R, cenario, T_min).TMP, 69.73) && ok;

% 2. MILP de referencia (alpha = 0.001, beta = 1)
[R, info] = resolverMILP(cenario, T_min);
m = avaliarRotas(R, cenario, T_min);
ok = conferir('MILP referencia', R, {[1 2]; 3; [4 5]}, m.TMP, 69.73) && ok;
ok = conferirValor('MILP referencia: Z do solver = Z recalculado', info.Z, m.Z) && ok;

% 3. MILP com a formulacao anterior (alpha = beta = 1): Z = 980,18
c1 = cenario; c1.alpha = 1; c1.beta = 1;
[R, info] = resolverMILP(c1, T_min);
ok = conferir('MILP alpha = beta = 1', R, {[1 5]; [2 3]; 4}, info.Z, 980.18) && ok;

if ok
    fprintf('\nTODOS OS TESTES PASSARAM.\n');
else
    fprintf('\nATENCAO: houve divergencias (ver acima).\n');
end

% ---------------------------------------------------------------------
function ok = conferir(nome, rotas, rotasEsperadas, valor, valorEsperado)
    ok = isequal(cellfun(@(r) r(:)', rotas, 'UniformOutput', false), ...
                 cellfun(@(r) r(:)', rotasEsperadas, 'UniformOutput', false)) ...
         && abs(valor - valorEsperado) <= 0.01;
    txt = cellfun(@mat2str, rotas, 'UniformOutput', false);
    rotTxt = strjoin(txt(:)', ' | ');
    fprintf('%-28s %s  valor = %.2f (esperado %.2f)  %s\n', nome, rotTxt, ...
        valor, valorEsperado, ternario(ok, 'OK', 'DIVERGE'));
end

function ok = conferirValor(nome, a, b)
    ok = abs(a - b) <= 0.01;
    fprintf('%-28s %.4f vs %.4f  %s\n', nome, a, b, ternario(ok, 'OK', 'DIVERGE'));
end

function s = ternario(c, a, b)
    if c, s = a; else, s = b; end
end
