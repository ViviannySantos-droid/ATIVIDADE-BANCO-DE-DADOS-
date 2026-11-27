
-- =====================================================================
-- Atividade-04 · Questão 3 (2,0) – Procedure aplicar_rendimento
-- Aluno(s): Vivianny Miranda dos Santos
-- =====================================================================
-- Crie a procedure aplicar_rendimento(IN p_taxa DECIMAL(5,2),
-- OUT p_qtd INT), que paga o rendimento do mês para as contas
-- ATIVAS com saldo maior que zero.
--
--   * se p_taxa <= 0 -> SIGNAL 'Taxa inválida'
--   * rendimento = ROUND(saldo * p_taxa / 100, 2)
--   * o saldo aumenta o valor do rendimento;
--   * registre em movimentacoes: conta, 'credito',
--     rendimento, 'Rendimento';
--   * p_qtd = quantidade de contas que receberam rendimento;
--   * tudo dentro de uma TRANSAÇÃO;
--   * em caso de erro: ROLLBACK e RESIGNAL.
-- =====================================================================

USE DBatividade4;

-- --------------------------- SUA RESPOSTA ----------------------------

DROP PROCEDURE IF EXISTS aplicar_rendimento;

DELIMITER $$

CREATE PROCEDURE aplicar_rendimento(
    IN p_taxa DECIMAL(5,2),
    OUT p_qtd INT
)
BEGIN

    -- Tratamento de erros: desfaz a transação se ocorrer uma exceção
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Inicializa a quantidade de contas
    SET p_qtd = 0;

    -- Valida a taxa de rendimento
    IF p_taxa <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Taxa inválida';
    END IF;

    -- Inicia a transação
    START TRANSACTION;

    -- Registra as movimentações usando o saldo antigo
    INSERT INTO movimentacoes (
        id_conta,
        tipo,
        valor,
        descricao
    )
    SELECT
        id_conta,
        'credito',
        ROUND(saldo * p_taxa / 100, 2),
        'Rendimento'
    FROM contas
    WHERE status = 'ATIVA'
      AND saldo > 0;

    -- Guarda a quantidade de movimentações inseridas
    SET p_qtd = ROW_COUNT();

    -- Atualiza os saldos das contas que receberam rendimento
    UPDATE contas
    SET saldo = saldo + ROUND(saldo * p_taxa / 100, 2)
    WHERE status = 'ATIVA'
      AND saldo > 0;

    -- Confirma todas as alterações
    COMMIT;

END $$

DELIMITER ;


-- ------------------------------ TESTES -------------------------------
-- Antes, rode sql/02_voltar_dados_iniciais.sql.
-- Execute os testes abaixo na ordem indicada.

-- TESTE 1: Aplicar rendimento de 1,5%
CALL aplicar_rendimento(1.5, @q);

-- Consultar a quantidade de contas que receberam rendimento
SELECT @q;

-- Resultado esperado: 3.


-- TESTE 2: Consultar os saldos atualizados
SELECT id_conta, titular, saldo
FROM contas;

-- Resultado esperado:
-- Ana:   1015.00
-- Bruno: 507.50
-- Carla: 203.00
-- Diego: 0.00
-- Elisa: 300.00


-- TESTE 3: Consultar as movimentações de rendimento
SELECT *
FROM movimentacoes
WHERE descricao = 'Rendimento';

-- Resultado esperado:
-- 3 movimentações:
-- Ana: 15.00
-- Bruno: 7.50
-- Carla: 3.00


-- TESTE 4: Testar uma taxa inválida
CALL aplicar_rendimento(0, @q);

-- Resultado esperado:
-- ERROR 1644 (45000): Taxa inválida.


-- ------------------------- RESPOSTA TEÓRICA --------------------------
-- Pergunta: Por que Diego e Elisa não receberam nada?
--
-- Resposta: Diego não recebeu rendimento porque possui saldo igual
-- a zero. Elisa não recebeu rendimento porque sua conta está
-- bloqueada. A procedure considera somente contas com status
-- 'ATIVA' e saldo maior que zero.


-- ------------------------- RESULTADO OBTIDO --------------------------
/*
RESULTADO OBTIDO – QUESTÃO 3

TESTE 1:
CALL aplicar_rendimento(1.5, @q);

Resultado: Executado com sucesso.
Quantidade de contas que receberam rendimento: 3.

TESTE 2:
SELECT id_conta, titular, saldo FROM contas;

Resultado:
Ana: R$ 1015.00
Bruno: R$ 507.50
Carla: R$ 203.00
Diego: R$ 0.00
Elisa: R$ 300.00

TESTE 3:
SELECT * FROM movimentacoes
WHERE descricao = 'Rendimento';

Resultado: 3 movimentações registradas.
Ana: R$ 15.00
Bruno: R$ 7.50
Carla: R$ 3.00

TESTE 4:
CALL aplicar_rendimento(0, @q);

Resultado: ERROR 1644 (45000): Taxa inválida.

CONCLUSÃO:
A procedure aplicou o rendimento somente às contas ativas
com saldo maior que zero.

A transação garante que as alterações sejam confirmadas
somente quando todas as operações forem realizadas com sucesso.
Caso ocorra algum erro durante a execução, o ROLLBACK
desfaz as alterações realizadas na transação.
*/



