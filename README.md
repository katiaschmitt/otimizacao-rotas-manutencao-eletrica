# Otimização de Rotas para Frotas de Manutenção Elétrica

Código-fonte, dados e resultados da dissertação de mestrado **"Otimização de Rotas para Frotas de Manutenção Elétrica com Base em Falhas de Fornecimento de Energia"**, de Katia Schmitt Pollheim, apresentada ao Programa de Pós-Graduação em Computação (PPGC) da Universidade do Vale do Itajaí (UNIVALI), Mestrado em Computação Aplicada.

O repositório contém um modelo de Programação Linear Inteira Mista (MILP) para o despacho e o roteamento de múltiplas equipes de manutenção após falhas simultâneas em uma rede de distribuição, aplicado ao sistema IEEE de 33 barras. A função objetivo minimiza o tempo de conclusão dos atendimentos ponderado pela prioridade das ocorrências (α = 0,001; β = 1), com o deslocamento das equipes atuando apenas como critério de desempate.

## Requisitos

- MATLAB
- [YALMIP](https://yalmip.github.io/)
- [Gurobi Optimizer](https://www.gurobi.com/) com licença válida (licença acadêmica gratuita disponível no site da Gurobi)
- [MATPOWER](https://matpower.org/), para o caso `case33bw` (sistema IEEE de 33 barras)

## Estrutura

| Pasta / arquivo | Conteúdo |
|---|---|
| `main.m` | Carrega o IEEE 33 barras e o cenário de teste e calcula as matrizes de distâncias e tempos |
| `executarModelo.m` | Monta e resolve o modelo MILP no cenário de teste (scripts originais da dissertação) |
| `declararVariaveis.m`, `montarModelo.m`, `montarFuncaoObjetivo.m`, `resolverModelo.m`, ... | Etapas do modelo usadas por `executarModelo.m` |
| `Funcoes/adicionarRestricao1.m` ... `adicionarRestricao7.m` | As sete restrições do modelo (Capítulo 5) |
| `Funcoes/resolverMILP.m` | O mesmo modelo em forma de função, usado nos experimentos |
| `Funcoes/despachoIndependente.m` | Algoritmo 1: despacho independente (sem coordenação) |
| `Funcoes/heuristicaGulosa.m` | Algoritmos 2 e 3: heurísticas *nearest-first* e *priority-first* |
| `Funcoes/avaliarRotas.m` | Indicadores: TMP, tempo médio e máximo, distância, balanceamento |
| `Funcoes/gerarInstancia.m` | Geração de instâncias aleatórias com semente registrada |
| `Dados/` | Cenário de teste e comprimentos dos 32 ramos |
| `testarImplementacao.m` | Verifica o modelo e as heurísticas contra valores obtidos por enumeração exaustiva |
| `Experimentos/rodarExperimentosPrincipal.m` | Experimento principal da dissertação (5 e 8 ocorrências, 30 instâncias cada, 6 configurações) |
| `Experimentos/rodarExperimentos.m` | Versão estendida, com 10 ocorrências e análises de sensibilidade (não executadas na dissertação) |
| `Experimentos/Resultados/` | Resultados do experimento principal em CSV |
| `exportarAnimacao.m`, `animacao_rotas.html` | Animação das rotas (abrir o HTML no navegador) |
| `Figuras/` | Figura do cenário de teste |

## Como reproduzir os resultados

1. Instale os requisitos e confirme que `case33bw` e `sdpsettings('solver','gurobi')` funcionam no MATLAB.
2. Na pasta raiz do repositório, rode `testarImplementacao`. Todos os itens devem terminar com OK.
3. Rode `Experimentos/rodarExperimentosPrincipal`. Os arquivos CSV são gravados em `Experimentos/Resultados`:
   - `resultados.csv`: uma linha por instância e configuração;
   - `resumo.csv`: médias por tamanho e configuração;
   - `comparacao_pareada.csv`: o modelo MILP contra cada configuração de referência (vitórias, empates, derrotas, redução média e mediana do TMP).

As instâncias são geradas com sementes fixas (1000·n + k), de modo que os resultados podem ser reproduzidos. Os tempos de resolução dependem do computador.

## Principais resultados

| Ocorrências | Redução média do TMP em relação ao despacho independente | Instâncias em que o MILP foi superado |
|---|---|---|
| 5 | 19,1% | 0 de 30 |
| 8 | 24,1% | 0 de 30 |

Os resultados completos e sua discussão estão no Capítulo 7 da dissertação.

## Licença

Código distribuído sob a licença MIT (arquivo `LICENSE`). Ao reutilizá-lo, cite a dissertação.

## Como citar

POLLHEIM, Katia Schmitt. **Otimização de Rotas para Frotas de Manutenção Elétrica com Base em Falhas de Fornecimento de Energia**. Dissertação (Mestrado em Computação Aplicada) – Programa de Pós-Graduação em Computação, Universidade do Vale do Itajaí, Itajaí, 2027.
