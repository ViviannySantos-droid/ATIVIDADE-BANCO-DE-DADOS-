
-- =====================================================================
-- Atividade-04 · Questão 4 (2,0) – Trigger trg_mov_bi (BEFORE INSERT)
-- Aluno(s): Vivianny Miranda dos Santos
-- =====================================================================
-- Crie o trigger trg_mov_bi, que dispara ANTES de cada INSERT em
-- movimentacoes e arruma/valida a linha que vai entrar (NEW):
--
--   1. tipo em minúsculo e sem espaços nas pontas: LOWER(TRIM(NEW.tipo));
--   2. o tipo só pode ser 'credito' ou 'debito' -> senão SIGNAL 'Tipo inválido';
--   3. o valor precisa ser maior que zero -> senão SIGNAL 'Valor inválido';
--   4. se a descrição vier vazia ou NULL, grave 'Sem descrição'.
--
-- Lembre: no BEFORE INSERT dá para mudar a linha com SET NEW.coluna = ...
-- =====================================================================

USE DBatividade4;

-- --------------------------- SUA RESPOSTA ----------------------------

DROP TRIGGER IF EXISTS trg_mov_bi;

DELIMITER $$

CREATE TRIGGER trg_mov_bi
BEFORE INSERT ON movimentacoes
FOR EACH ROW
BEGIN

    -- 1. Padroniza o tipo: remove espaços e transforma em minúsculo
    SET NEW.tipo = LOWER(TRIM(NEW.tipo));

    -- 2. Verifica se o tipo é válido
    IF NEW.tipo NOT IN ('credito', 'debito') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tipo inválido';
    END IF;

    -- 3. Verifica se o valor é maior que zero
    IF NEW.valor <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Valor inválido';
    END IF;

    -- 4. Verifica se a descrição está vazia ou NULL
    IF NEW.descricao IS NULL OR TRIM(NEW.descricao) = '' THEN
        SET NEW.descricao = 'Sem descrição';
    END IF;

END $$

DELIMITER ;


-- ------------------------------ TESTES -------------------------------
-- Antes, rode sql/02_voltar_dados_iniciais.sql.
-- Execute os testes abaixo UM POR VEZ.

-- TESTE 1: Inserir crédito com espaços e letras maiúsculas
INSERT INTO movimentacoes
(id_conta, tipo, valor, descricao)
VALUES (1, ' CREDITO ', 50, 'Bônus');

-- Resultado esperado:
-- Inserção realizada com sucesso.
-- Tipo armazenado: 'credito'.


-- TESTE 2: Inserir débito com descrição vazia
INSERT INTO movimentacoes
(id_conta, tipo, valor, descricao)
VALUES (1, 'debito', 20, '');

-- Resultado esperado:
-- Inserção realizada com sucesso.
-- Descrição armazenada: 'Sem descrição'.


-- TESTE 3: Inserir tipo inválido
INSERT INTO movimentacoes
(id_conta, tipo, valor, descricao)
VALUES (1, 'pix', 10, 'Teste');

-- Resultado esperado:
-- ERROR 1644 (45000): Tipo inválido.


-- TESTE 4: Inserir valor igual a zero
INSERT INTO movimentacoes
(id_conta, tipo, valor, descricao)
VALUES (1, 'debito', 0, 'Teste');

-- Resultado esperado:
-- ERROR 1644 (45000): Valor inválido.


-- CONSULTA FINAL: Conferir as movimentações inseridas
SELECT * FROM movimentacoes
WHERE id_mov > 6;

-- Resultado esperado:
-- Somente as duas primeiras movimentações foram inseridas.


-- ------------------------- RESPOSTA TEÓRICA --------------------------
-- Pergunta: Este trigger também vale quando a procedure sacar (Q1)
-- grava uma movimentação? Por quê?
--
-- Resposta: Sim. Porque o trigger está associado à tabela
-- movimentacoes e é executado automaticamente antes de qualquer
-- INSERT nessa tabela, inclusive quando a inserção é realizada
-- por uma procedure, como a sacar (Q1).


-- ------------------------- RESULTADO OBTIDO --------------------------
/*
RESULTADO OBTIDO – QUESTÃO 4

Teste 1:
INSERT com tipo ' CREDITO ' e valor 50.
Resultado: Inserção realizada com sucesso.
Tipo armazenado: 'credito'.

Teste 2:
INSERT com tipo 'debito', valor 20 e descrição vazia.
Resultado: Inserção realizada com sucesso.
Descrição armazenada: 'Sem descrição'.

Teste 3:
INSERT com tipo 'pix' e valor 10.
Resultado: ERROR 1644 (45000): Tipo inválido.

Teste 4:
INSERT com tipo 'debito' e valor 0.
Resultado: ERROR 1644 (45000): Valor inválido.

Consulta final:
SELECT * FROM movimentacoes WHERE id_mov > 6;

Resultado: Foram retornadas somente as duas movimentações válidas.

Conclusão:
O trigger trg_mov_bi foi criado e executado corretamente,
validando e padronizando os dados antes da inserção.
*/



