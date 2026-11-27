
-- =====================================================================
-- Atividade-04 · Questão 2 (2,0) – Procedure resumo_conta (parâmetros OUT)
-- Aluno(s): Vivianny Miranda dos Santos
-- =====================================================================
-- Crie a procedure resumo_conta(IN p_conta INT,
--                               OUT p_creditos DECIMAL(10,2),
--                               OUT p_debitos DECIMAL(10,2),
--                               OUT p_qtd INT)
--
-- que devolve, para a conta p_conta:
--   * p_creditos: soma dos valores das movimentações do tipo 'credito';
--   * p_debitos: soma dos valores das movimentações do tipo 'debito';
--   * p_qtd: quantidade de movimentações da conta.
--
-- Conta sem movimentação deve devolver 0 nas duas somas,
-- e não NULL.
-- =====================================================================

USE DBatividade4;

-- --------------------------- SUA RESPOSTA ----------------------------

DROP PROCEDURE IF EXISTS resumo_conta;

DELIMITER $$

CREATE PROCEDURE resumo_conta(
    IN p_conta INT,
    OUT p_creditos DECIMAL(10,2),
    OUT p_debitos DECIMAL(10,2),
    OUT p_qtd INT
)
BEGIN

    -- Calcula a soma dos créditos da conta
    SELECT IFNULL(SUM(valor), 0)
    INTO p_creditos
    FROM movimentacoes
    WHERE id_conta = p_conta
      AND tipo = 'credito';

    -- Calcula a soma dos débitos da conta
    SELECT IFNULL(SUM(valor), 0)
    INTO p_debitos
    FROM movimentacoes
    WHERE id_conta = p_conta
      AND tipo = 'debito';

    -- Conta a quantidade de movimentações da conta
    SELECT COUNT(*)
    INTO p_qtd
    FROM movimentacoes
    WHERE id_conta = p_conta;

END $$

DELIMITER ;


-- ------------------------------ TESTES -------------------------------
-- Antes, rode sql/02_voltar_dados_iniciais.sql.
-- Execute os testes abaixo na ordem apresentada.

-- TESTE 1: Consultar as movimentações da conta 2 (Bruno)
CALL resumo_conta(2, @c, @d, @q);

SELECT @c, @d, @q;

-- Resultado esperado:
-- 600.00 | 100.00 | 2
-- Bruno possui 600.00 em créditos e 100.00 em débitos.
-- Total de movimentações: 2.


-- TESTE 2: Consultar as movimentações da conta 1 (Ana)
CALL resumo_conta(1, @c, @d, @q);

SELECT @c, @d, @q;

-- Resultado esperado:
-- 1000.00 | 0.00 | 1
-- Ana possui 1000.00 em créditos e nenhum débito.
-- Total de movimentações: 1.


-- TESTE 3: Consultar as movimentações da conta 4 (Diego)
CALL resumo_conta(4, @c, @d, @q);

SELECT @c, @d, @q;

-- Resultado esperado:
-- 0.00 | 0.00 | 0
-- Diego não possui movimentações.
-- As somas retornam zero em vez de NULL.


-- ------------------------- RESPOSTA TEÓRICA --------------------------
-- Pergunta: Para o Bruno, quanto dá @c - @d?
-- Bate com o saldo dele?
--
-- Resposta: Para Bruno, @c - @d = 600.00 - 100.00 = 500.00.
-- Sim, o resultado corresponde ao saldo atual da conta dele.


-- ------------------------- RESULTADO OBTIDO --------------------------
/*
RESULTADO OBTIDO – QUESTÃO 2

TESTE 1:
CALL resumo_conta(2, @c, @d, @q);
SELECT @c, @d, @q;

Resultado:
Créditos: 600.00
Débitos: 100.00
Quantidade de movimentações: 2.

TESTE 2:
CALL resumo_conta(1, @c, @d, @q);
SELECT @c, @d, @q;

Resultado:
Créditos: 1000.00
Débitos: 0.00
Quantidade de movimentações: 1.

TESTE 3:
CALL resumo_conta(4, @c, @d, @q);
SELECT @c, @d, @q;

Resultado:
Créditos: 0.00
Débitos: 0.00
Quantidade de movimentações: 0.

PERGUNTA:
Para Bruno:
@c - @d = 600.00 - 100.00 = 500.00.

O resultado corresponde ao saldo atual da conta.

CONCLUSÃO:
A procedure resumo_conta foi criada para consultar
as movimentações de uma conta, retornando a soma
dos créditos, a soma dos débitos e a quantidade
de movimentações utilizando parâmetros OUT.

A função IFNULL garantiu que contas sem movimentações
retornassem zero em vez de NULL.
*/



