-- =====================================================================
-- ReCircuito - Arquivo 06: consultas de relatório
-- Dica no Workbench: selecione UMA consulta e use Ctrl+Enter.
-- =====================================================================
USE recircuito;

-- 1) Quantos kg foram coletados por categoria
SELECT cat.nome AS categoria,
       SUM(i.quantidade) AS unidades,
       SUM(i.peso_kg)    AS peso_kg
FROM coleta c
JOIN item_coleta i             ON i.id_coleta = c.id_coleta
JOIN modelo_equipamento me     ON me.id_modelo = i.id_modelo
JOIN categoria_equipamento cat ON cat.id_categoria = me.id_categoria
WHERE c.status = 'realizada'
GROUP BY cat.nome
ORDER BY peso_kg DESC;

-- 2) Ranking de geradores (kg descartados e CO2 estimado)
SELECT * FROM vw_impacto_gerador ORDER BY kg_descartados DESC;

-- 3) Impacto de cada lote: taxa de recuperação, valor e CO2 evitado
SELECT p.id_lote,
       p.peso_total_kg,
       r.peso_recuperado_kg,
       ROUND(100 * r.peso_recuperado_kg / p.peso_total_kg, 2) AS taxa_recuperacao_pct,
       ROUND(r.valor_estimado_rs, 2) AS valor_estimado_rs,
       ROUND(r.co2_evitado_kg, 2)    AS co2_evitado_kg
FROM vw_peso_lote p
JOIN vw_recuperacao_lote r ON r.id_lote = p.id_lote;

-- 4) Materiais recuperados no total
SELECT m.nome AS material,
       SUM(rm.peso_recuperado_kg) AS kg_recuperados,
       ROUND(SUM(rm.peso_recuperado_kg * m.valor_kg), 2) AS valor_estimado_rs
FROM recuperacao_material rm
JOIN material m ON m.id_material = rm.id_material
GROUP BY m.nome
ORDER BY valor_estimado_rs DESC;

-- 5) Recicladores com licença vencida ou a vencer
SELECT * FROM vw_licencas_a_vencer;

-- 6) Próximas coletas agendadas
SELECT c.id_coleta, u.nome AS gerador, p.nome AS ponto, c.data_agendada
FROM coleta c
JOIN gerador g      ON g.id_gerador = c.id_gerador
JOIN usuario u      ON u.id_usuario = g.id_usuario
JOIN ponto_coleta p ON p.id_ponto = c.id_ponto
WHERE c.status = 'agendada'
ORDER BY c.data_agendada;

-- 7) Itens por condição (os funcionais podem ser reaproveitados)
SELECT condicao, SUM(quantidade) AS unidades, SUM(peso_kg) AS peso_kg
FROM item_coleta
GROUP BY condicao;

-- 8) Certificados emitidos (consulta pública, sem dados pessoais)
SELECT * FROM vw_certificado_publico;

-- 9) Histórico de auditoria
SELECT * FROM log_auditoria ORDER BY id_log DESC;
