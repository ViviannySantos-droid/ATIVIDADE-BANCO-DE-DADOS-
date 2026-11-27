
-- =====================================================================
-- Atividade-04 · Questão 5 (2,0) – Trigger trg_contas_au (AFTER UPDATE)
-- Aluno(s): Vivianny Miranda dos Santos
-- =====================================================================
-- O banco precisa guardar o histórico de todas as mudanças de saldo.
-- Crie o trigger trg_contas_au, que dispara DEPOIS de cada UPDATE em
-- contas e, SÓ QUANDO O SALDO MUDOU (OLD.saldo <> NEW.saldo), grava
-- uma linha na tabela auditoria com:
--   id_conta, saldo_antigo (OLD.saldo), saldo_novo (NEW.saldo),
--   usuario (CURRENT_USER()) e data_hora (NOW()).
-- Se o UPDATE mudou só o titular ou o status, não grava nada.
-- =====================================================================

USE DBatividade4;

-- --------------------------- SUA RESPOSTA ----------------------------

DROP TRIGGER IF EXISTS trg_contas_au;

DELIMITER $$

CREATE TRIGGER trg_contas_au
AFTER UPDATE ON contas
FOR EACH ROW
BEGIN

    -- Verifica se o saldo foi alterado
    IF OLD.saldo <> NEW.saldo THEN

        -- Registra a alteração na tabela auditoria
        INSERT INTO auditoria (
            id_conta,
            saldo_antigo,
            saldo_novo,
            usuario,
            data_hora
        )
        VALUES (
            OLD.id_conta,
            OLD.saldo,
            NEW.saldo,
            CURRENT_USER(),
            NOW()
        );

    END IF;

END $$

DELIMITER ;


-- ------------------------------ TESTES -------------------------------
-- Antes, rode sql/02_voltar_dados_iniciais.sql.
-- Execute os testes abaixo em sequência, um por vez.

-- TESTE 1: Alterar o saldo da conta 4
UPDATE contas
SET saldo = saldo + 100
WHERE id_conta = 4;

SELECT * FROM auditoria;

-- Resultado esperado:
-- 1 linha: conta 4, saldo antigo 0.00 -> saldo novo 100.00.


-- TESTE 2: Alterar somente o titular da conta 4
UPDATE contas
SET titular = 'Diego S.'
WHERE id_conta = 4;

SELECT * FROM auditoria;

-- Resultado esperado:
-- Continua com apenas 1 linha na tabela auditoria,
-- pois o saldo não foi alterado.


-- TESTE 3: Executar a procedure sacar da Questão 1
CALL sacar(2, 50);

SELECT * FROM auditoria;

-- Resultado esperado:
-- 2 linhas na tabela auditoria.
-- A nova linha corresponde à conta 2:
-- Saldo antigo: 500.00.
-- Saldo novo: 450.00.


-- ------------------------- RESPOSTA TEÓRICA --------------------------
-- Pergunta: Ninguém chamou o trigger no CALL sacar. Como a linha
-- apareceu na auditoria?
--
-- Resposta: Porque o trigger está associado à tabela contas e é
-- executado automaticamente sempre que ocorre um UPDATE nessa tabela.
-- Como a procedure sacar realiza uma atualização no saldo da conta,
-- o trigger é disparado automaticamente e registra a alteração
-- na tabela auditoria.


-- ------------------------- RESULTADO OBTIDO --------------------------
/*
RESULTADO OBTIDO – QUESTÃO 5

Teste 1:
UPDATE no saldo da conta 4.
Resultado: 1 registro inserido na tabela auditoria.
Saldo anterior: 0.00.
Saldo novo: 100.00.

Teste 2:
UPDATE somente no titular da conta 4.
Resultado: Nenhum novo registro na auditoria.
A tabela continuou com 1 registro.

Teste 3:
CALL sacar(2, 50).
Resultado: 1 novo registro inserido automaticamente
na tabela auditoria.
Saldo anterior: 500.00.
Saldo novo: 450.00.

Conclusão:
O trigger trg_contas_au foi executado corretamente,
registrando somente as alterações realizadas nos saldos.
*/


