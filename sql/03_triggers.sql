-- =====================================================================
-- ReCircuito - Arquivo 03: triggers
-- Trigger = código que o banco executa sozinho antes/depois de um
-- INSERT, UPDATE ou DELETE. Aqui servem para proteger as regras do negócio.
-- DELIMITER $$ : troca o "fim de comando" para o ; de dentro do trigger
-- não encerrar o CREATE TRIGGER antes da hora.
-- SIGNAL: gera um erro com mensagem e cancela a operação.
-- =====================================================================
USE recircuito;
DELIMITER $$

-- 1) Não deixa criar lote para reciclador com licença vencida
CREATE TRIGGER trg_lote_licenca
BEFORE INSERT ON lote
FOR EACH ROW
BEGIN
  DECLARE v_validade DATE;

  SELECT validade_licenca INTO v_validade
  FROM reciclador
  WHERE id_reciclador = NEW.id_reciclador;

  IF v_validade < CURDATE() THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Reciclador com licença vencida não pode receber lotes.';
  END IF;
END$$

-- 2) O status do lote só pode seguir a ordem: aberto, enviado, processado, certificado
CREATE TRIGGER trg_lote_status
BEFORE UPDATE ON lote
FOR EACH ROW
BEGIN
  IF NEW.status <> OLD.status THEN
    IF NOT ( (OLD.status = 'aberto'     AND NEW.status = 'enviado')
          OR (OLD.status = 'enviado'    AND NEW.status = 'processado')
          OR (OLD.status = 'processado' AND NEW.status = 'certificado') ) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Mudança de status do lote não permitida.';
    END IF;
  END IF;
END$$

-- 3) Só entram em lote itens de coletas já realizadas
CREATE TRIGGER trg_item_em_lote
BEFORE INSERT ON lote_item
FOR EACH ROW
BEGIN
  DECLARE v_status VARCHAR(20);

  SELECT c.status INTO v_status
  FROM item_coleta i
  JOIN coleta c ON c.id_coleta = i.id_coleta
  WHERE i.id_item = NEW.id_item;

  IF v_status <> 'realizada' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Só é possível usar itens de coletas realizadas.';
  END IF;
END$$

-- 4) Auditoria: guarda no log toda mudança de status do lote
CREATE TRIGGER trg_auditoria_lote
AFTER UPDATE ON lote
FOR EACH ROW
BEGIN
  IF NEW.status <> OLD.status THEN
    INSERT INTO log_auditoria (tabela, id_registro, acao, valor_antigo, valor_novo, usuario_db)
    VALUES ('lote', OLD.id_lote, 'MUDANCA_STATUS', OLD.status, NEW.status, CURRENT_USER());
  END IF;
END$$

DELIMITER ;
