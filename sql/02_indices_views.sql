-- =====================================================================
-- ReCircuito - Arquivo 02: índices e views
-- Índice = deixa a busca mais rápida.
-- View   = uma consulta salva, que se usa como se fosse uma tabela.
-- Os totais (peso, CO2...) ficam em views, e não gravados nas tabelas.
-- =====================================================================
USE recircuito;

-- ---------- Índices ----------
CREATE INDEX idx_coleta_status      ON coleta (status, data_agendada);
CREATE INDEX idx_lote_status        ON lote (status);
CREATE INDEX idx_reciclador_validade ON reciclador (validade_licenca);

-- ---------- Views ----------

-- Peso total de cada lote
CREATE VIEW vw_peso_lote AS
SELECT l.id_lote,
       r.razao_social,
       l.status,
       SUM(i.peso_kg) AS peso_total_kg
FROM lote l
JOIN reciclador r  ON r.id_reciclador = l.id_reciclador
JOIN lote_item li  ON li.id_lote = l.id_lote
JOIN item_coleta i ON i.id_item = li.id_item
GROUP BY l.id_lote, r.razao_social, l.status;

-- Materiais recuperados em cada lote, com valor estimado e CO2 evitado
CREATE VIEW vw_recuperacao_lote AS
SELECT rm.id_lote,
       SUM(rm.peso_recuperado_kg)                          AS peso_recuperado_kg,
       SUM(rm.peso_recuperado_kg * m.valor_kg)             AS valor_estimado_rs,
       SUM(rm.peso_recuperado_kg * m.fator_co2_evitado_kg) AS co2_evitado_kg
FROM recuperacao_material rm
JOIN material m ON m.id_material = rm.id_material
GROUP BY rm.id_lote;

-- Quanto cada gerador descartou corretamente e o CO2 estimado
CREATE VIEW vw_impacto_gerador AS
SELECT g.id_gerador,
       u.nome AS gerador,
       SUM(i.peso_kg) AS kg_descartados,
       SUM(i.peso_kg * cat.fator_co2_kg_por_kg) AS co2_estimado_kg
FROM gerador g
JOIN usuario u                      ON u.id_usuario = g.id_usuario
JOIN coleta c                       ON c.id_gerador = g.id_gerador
JOIN item_coleta i                  ON i.id_coleta = c.id_coleta
JOIN modelo_equipamento me          ON me.id_modelo = i.id_modelo
JOIN categoria_equipamento cat      ON cat.id_categoria = me.id_categoria
WHERE c.status = 'realizada'
GROUP BY g.id_gerador, u.nome;

-- Recicladores com licença vencida ou que vence em até 60 dias
CREATE VIEW vw_licencas_a_vencer AS
SELECT razao_social,
       validade_licenca,
       DATEDIFF(validade_licenca, CURDATE()) AS dias_restantes
FROM reciclador
WHERE validade_licenca <= DATE_ADD(CURDATE(), INTERVAL 60 DAY);

-- Consulta pública de certificado (sem dados pessoais)
CREATE VIEW vw_certificado_publico AS
SELECT c.codigo, c.emitido_em, p.razao_social AS reciclador, p.peso_total_kg
FROM certificado c
JOIN vw_peso_lote p ON p.id_lote = c.id_lote;
