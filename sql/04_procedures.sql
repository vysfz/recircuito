-- =====================================================================
-- ReCircuito - Arquivo 04: stored procedures
-- Procedure = "função" guardada no banco, chamada com CALL.
-- Transação = grupo de comandos que ou dá tudo certo (COMMIT) ou é
-- totalmente desfeito (ROLLBACK).
-- =====================================================================
USE recircuito;
DELIMITER $$

-- 1) Agenda uma coleta
CREATE PROCEDURE sp_agendar_coleta(
  IN p_id_gerador INT,
  IN p_id_ponto   INT,
  IN p_id_veiculo INT,
  IN p_data       DATE
)
BEGIN
  IF p_data < CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A data da coleta não pode ser no passado.';
  END IF;

  INSERT INTO coleta (id_gerador, id_ponto, id_veiculo, data_agendada)
  VALUES (p_id_gerador, p_id_ponto, p_id_veiculo, p_data);

  SELECT LAST_INSERT_ID() AS id_coleta_criada;
END$$

-- 2) Cria um lote com todos os itens de uma coleta (usa transação)
CREATE PROCEDURE sp_criar_lote(
  IN p_id_reciclador INT,
  IN p_id_coleta     INT
)
BEGIN
  DECLARE v_id_lote INT;

  -- Se qualquer comando abaixo der erro, desfaz tudo
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SELECT 'Erro: o lote não foi criado (ROLLBACK executado).' AS mensagem;
  END;

  START TRANSACTION;

  IF (SELECT COUNT(*) FROM item_coleta WHERE id_coleta = p_id_coleta) = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A coleta não tem itens.';
  END IF;

  INSERT INTO lote (id_reciclador) VALUES (p_id_reciclador);
  SET v_id_lote = LAST_INSERT_ID();

  INSERT INTO lote_item (id_lote, id_item)
  SELECT v_id_lote, id_item
  FROM item_coleta
  WHERE id_coleta = p_id_coleta;

  COMMIT;
  SELECT v_id_lote AS id_lote_criado, 'Lote criado com sucesso.' AS mensagem;
END$$

-- 3) Emite o certificado de um lote já processado (usa transação)
CREATE PROCEDURE sp_emitir_certificado(IN p_id_lote INT)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SELECT 'Erro: certificado não emitido (ROLLBACK executado).' AS mensagem;
  END;

  START TRANSACTION;

  -- O trigger trg_lote_status confere se o lote já estava "processado"
  UPDATE lote SET status = 'certificado' WHERE id_lote = p_id_lote;

  INSERT INTO certificado (id_lote, codigo)
  VALUES (p_id_lote, CONCAT('RC-', YEAR(NOW()), '-', LPAD(p_id_lote, 6, '0')));

  COMMIT;
  SELECT codigo, emitido_em FROM certificado WHERE id_lote = p_id_lote;
END$$

DELIMITER ;
