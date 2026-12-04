
%% PASSO 7 - DECLARAR VARIAVEIS DE DECISAO

fprintf('\n=== DECLARACAO DAS VARIAVEIS ===\n');

% Quantidades
nEquipes = cenario.numeroEquipes;
nFalhas = cenario.numeroFalhas;
nNos = nFalhas + 1;

% 1. Variavel binaria de roteamento
% x(i,j,k) = 1 se a equipe i percorre o trecho j -> k
x = binvar(nEquipes, nNos, nNos, 'full');

% 2. Variavel binaria de alocacao
% y(i,j) = 1 se a equipe i atende a falha j
y = binvar(nEquipes, nFalhas, 'full');

% 3. Variavel continua de inicio do atendimento
% s(j) = instante de inicio do atendimento da falha j
s = sdpvar(nFalhas, 1);

% Impedir deslocamentos de um no para ele mesmo
Cdiag = [];

for i = 1:nEquipes
    for j = 1:nNos
        Cdiag = [Cdiag, x(i,j,j) == 0];
    end
end

% Exibir dimensoes
fprintf('\nVariavel x (roteamento):\n');
disp(size(x));

fprintf('Variavel y (alocacao):\n');
disp(size(y));

fprintf('Variavel s (inicio do atendimento):\n');
disp(size(s));

fprintf('\nVariaveis declaradas com sucesso!\n');
