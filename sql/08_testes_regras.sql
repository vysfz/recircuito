-- =====================================================================
-- ReCircuito - Arquivo 08: testes das regras
-- Rode UMA linha por vez (Ctrl+Enter). Cada teste deve dar ERRO de propósito.
-- =====================================================================
USE recircuito;

-- 1) Lote para reciclador com licença vencida
-- ESPERADO: 'Reciclador com licença vencida não pode receber lotes.'
INSERT INTO lote (id_reciclador) VALUES (2);

-- 2) Pular etapa do lote (o lote 2 está "aberto" e não pode ir direto a "certificado")
-- ESPERADO: 'Mudança de status do lote não permitida.'
UPDATE lote SET status = 'certificado' WHERE id_lote = 2;

-- 3) Item de coleta que ainda não foi realizada (o item 10 é da coleta 5, agendada)
-- ESPERADO: 'Só é possível usar itens de coletas realizadas.'
INSERT INTO lote_item (id_lote, id_item) VALUES (2, 10);

-- 4) Mesmo item em dois lotes (o item 1 já está no lote 1)
-- ESPERADO: erro de chave duplicada (UNIQUE)
INSERT INTO lote_item (id_lote, id_item) VALUES (2, 1);

-- 5) Peso negativo
-- ESPERADO: erro de CHECK (peso_kg > 0)
INSERT INTO item_coleta (id_coleta, id_modelo, quantidade, peso_kg, condicao) VALUES (5, 1, 1, -1, 'sucata');

-- 6) Gerador que não existe
-- ESPERADO: erro de chave estrangeira (FOREIGN KEY)
INSERT INTO coleta (id_gerador, id_ponto, data_agendada) VALUES (999, 1, '2026-12-20');

-- 7) Transação com erro: a coleta 6 não tem itens, então nada é criado (ROLLBACK)
-- ESPERADO: mensagem 'Erro: o lote não foi criado (ROLLBACK executado).'
CALL sp_criar_lote(1, 6);
SELECT COUNT(*) AS total_de_lotes FROM lote;   -- continua 2

-- 8) Emitir certificado de lote que ainda não foi processado
-- ESPERADO: mensagem 'Erro: certificado não emitido (ROLLBACK executado).'
CALL sp_emitir_certificado(2);
SELECT COUNT(*) AS total_de_certificados FROM certificado;   -- continua 1
