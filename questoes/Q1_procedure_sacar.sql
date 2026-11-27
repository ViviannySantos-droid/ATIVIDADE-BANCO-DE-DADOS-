
-- =====================================================================
-- Atividade-04 · Questão 1 (2,0) – Procedure sacar
-- Aluno(s): Vivianny Miranda dos Santos
-- =====================================================================
-- Crie a procedure sacar(IN p_conta INT, IN p_valor DECIMAL(10,2))
-- que faz um saque na conta p_conta.
--
-- Antes de sacar, verifique, nesta ordem:
-- 1. O valor precisa ser maior que zero.
-- 2. A conta precisa existir.
-- 3. A conta precisa estar ATIVA.
-- 4. O saldo precisa ser maior ou igual ao valor do saque.
--
-- Se estiver tudo certo:
-- * Diminua o saldo da conta.
-- * Registre a movimentação como débito.
-- =====================================================================

USE DBatividade4;

-- --------------------------- RESPOSTA --------------------------------

DROP PROCEDURE IF EXISTS sacar;

DELIMITER $$

CREATE PROCEDURE sacar(
    IN p_conta INT,
    IN p_valor DECIMAL(10,2)
)
BEGIN
    DECLARE v_saldo DECIMAL(10,2);
    DECLARE v_status VARCHAR(10);

    -- 1. Verifica se o valor do saque é maior que zero
    IF p_valor <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Valor inválido';
    END IF;

    -- 2. Busca o saldo e o status da conta
    SELECT saldo, status
    INTO v_saldo, v_status
    FROM contas
    WHERE id_conta = p_conta;

    -- Verifica se a conta existe
    IF v_saldo IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Conta não encontrada';
    END IF;

    -- 3. Verifica se a conta está ativa
    IF v_status <> 'ATIVA' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Conta bloqueada';
    END IF;

    -- 4. Verifica se existe saldo suficiente
    IF v_saldo < p_valor THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Saldo insuficiente';
    END IF;

    -- Atualiza o saldo da conta, descontando o valor do saque
    UPDATE contas
    SET saldo = saldo - p_valor
    WHERE id_conta = p_conta;

    -- Registra a movimentação do saque
    INSERT INTO movimentacoes (
        id_conta,
        tipo,
        valor,
        descricao
    )
    VALUES (
        p_conta,
        'debito',
        p_valor,
        'Saque'
    );

END $$

DELIMITER ;

-- ------------------------------ TESTES -------------------------------

-- Antes dos testes, execute:
-- sql/02_voltar_dados_iniciais.sql
--
-- Execute um teste por vez.

-- TESTE 1: Saque válido
CALL sacar(2, 150);

-- Verifica o saldo atualizado de Bruno: 350.00
SELECT * FROM contas
WHERE id_conta = 2;

-- Verifica a nova movimentação: débito de 150.00
SELECT * FROM movimentacoes
WHERE id_conta = 2;

-- TESTE 2: Valor inválido
-- Esperado: ERROR 1644 (45000): Valor inválido
-- CALL sacar(1, 0);

-- TESTE 3: Conta inexistente
-- Esperado: ERROR 1644 (45000): Conta não encontrada
-- CALL sacar(9, 10);

-- TESTE 4: Conta bloqueada
-- Esperado: ERROR 1644 (45000): Conta bloqueada
-- CALL sacar(5, 10);

-- TESTE 5: Saldo insuficiente
-- Esperado: ERROR 1644 (45000): Saldo insuficiente
-- CALL sacar(3, 500);


-- ------------------------- RESULTADO OBTIDO --------------------------

-- TESTE 1: CALL sacar(2, 150);
-- Resultado esperado: Executado com sucesso.
-- O saldo da conta de Bruno foi atualizado de 500.00 para 350.00.
-- Uma nova movimentação foi registrada na tabela movimentacoes.
-- Tipo: debito
-- Valor: 150.00
-- Descrição: Saque

-- TESTE 2: CALL sacar(1, 0);
-- Resultado esperado: ERROR 1644 (45000): Valor inválido
-- O sistema não permite saques com valor zero ou negativo.

-- TESTE 3: CALL sacar(9, 10);
-- Resultado esperado: ERROR 1644 (45000): Conta não encontrada
-- O sistema identifica quando a conta informada não existe.

-- TESTE 4: CALL sacar(5, 10);
-- Resultado esperado: ERROR 1644 (45000): Conta bloqueada
-- O sistema impede movimentações em contas bloqueadas.

-- TESTE 5: CALL sacar(3, 500);
-- Resultado esperado: ERROR 1644 (45000): Saldo insuficiente
-- O sistema impede saques superiores ao saldo disponível.


-- ---------------------- COMENTÁRIO COMO RESPOSTA ----------------------

-- CONCLUSÃO:
-- A procedure sacar realiza as validações necessárias antes de
-- efetuar a operação, seguindo a ordem estabelecida no enunciado.
-- Quando todas as condições são atendidas, o saldo da conta é
-- atualizado e a movimentação do saque é registrada na tabela
-- movimentacoes como um débito.
--
-- Caso alguma validação falhe, a procedure interrompe a execução
-- e apresenta a mensagem de erro correspondente, impedindo que
-- o saque seja realizado indevidamente.
