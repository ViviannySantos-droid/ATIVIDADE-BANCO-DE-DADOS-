--Transações no Seu Computador--
/*
Passo 4 — Povoamento e Desafio Inicial
Comando SQL de Povoamento:
INSERT INTO contas (titular, saldo) VALUES ('Ana', 1000), ('Bruno', 500), ('Carla', 200), ('Diego', 0);
Desafio ('Elisa', -50): Ao executar o comando, o MySQL retorna o erro 
ERROR 1264 (22003): Out of range value for column saldo at row 1. 
Isso acontece porque a coluna saldo possui a restrição UNSIGNED, o que impede a gravação de valores menores que zero.

Exercício 1 — O Pix que a outra sessão não viu
Resultados da Tabela de Anotação:
(1) Valor de @@autocommit:
(2) Ana e Carla vistas pela Sessão B no T3: Ana R$ 1.000,00 | Carla R$ 200,00
(3) Ana e Carla vistas pela Sessão A no T4:Ana R$ 700,00 | Carla R$ 500,00
(4) Ana e Carla vistas por B depois do ROLLBACK : Ana R$ 1.000,00 | Carla R$ 200,00
(5) Ana e Carla vistas por B antes do  COMMIT : Ana R$ 1.000,00 | Carla R$ 200,00
(6) Ana e Carla vistas por B depois do COMMIT : Ana R$ 700,00 | Carla R$ 500,00
(7) Soma de todos os saldos no fim: R$ 1.700,00

Perguntas Conceituais:
a) Por que B não viu o Pix em? Qual propriedade ACID?
Resposta: Porque as alterações feitas por A ainda não haviam sido confirmadas via COMMIT.
A propriedade é o Isolamento.

b) O que o ROLLBACK desfez? Qual propriedade?
Resposta:Desfez o débito e o crédito pendentes, retornando as contas ao estado original.
A propriedade é a Atomicidade (tudo ou nada).

c) Por que a soma  continua igual? Qual propriedade?
Resposta:Porque o valor apenas mudou de conta sem criar ou destruir dinheiro. A propriedade é a Consistência.

d) E depois do COMMIT, se o servidor reiniciar? Qual propriedade?
Resposta:Os dados continuam salvos de forma permanente. A propriedade é a Durabilidade.

Exercício 2 — Três Pix numa transação só (SAVEPOINT)
Resultados da Tabela de Acompanhamento:
(1) Sessão A (Após Pix 1):Ana: 800 | Bruno: 700 | Carla: 200 | Diego: 0 | Soma: R$ 1.700,00

(2) Sessão A (Após Pix 2):Ana: 800 | Bruno: 550 | Carla: 200 | Diego: 150 | Soma: R$ 1.700,00

(3) Erro no Pix 3 ERROR 1264: Out of range value for column  saldo  (Carla tem R$ 200 e tentou transferir R$ 500, o que violou o UNSIGNED` )

(4) Sessão A (Se creditasse Diego ignorando a falha): Ana: 800 | Bruno: 550 | Carla: 200 | Diego: 650 | Soma: R$ 2.200,00 (violação da consistência)

(5) Sessão A (Após ROLLBACK TO SAVEPOINT pix2):Ana: 800 | Bruno: 550 | Carla: 200 | Diego: 150 | Soma: R$ 1.700,00

(6) Sessão B (Consultada durante a transação de A):Ana: 1000 | Bruno: 500 | Carla: 200 | Diego: 0 | Soma: R$ 1.700,00

(7) Sessão A (Após OLLBACK TO SAVEPOINT pix1):Ana: 800 | Bruno: 700 | Carla: 200 | Diego: 0 | Soma: R$ 1.700,00

(8) Tentativa de ROLLBACK TO SAVEPOINT pix2:ERROR 1305: SAVEPOINT pix2 does not exist (pois `pix2` foi destruído ao reverter para `pix1`)

(9) Sessão B (Após o COMMIT final): Ana: 800 | Bruno: 700 | Carla: 200 | Diego: 0 | **Soma: R$ 1.700,00**

Pergunta Conceitual:
d) Em (6), por que a Sessão B ainda via os saldos iniciais?**
  Resposta:Devido ao Isolamento da transação, que impede outras conexões de lerem dados não confirmados (*Dirty Read*)
*/