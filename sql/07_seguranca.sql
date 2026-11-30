-- =====================================================================
-- ReCircuito - Arquivo 07: segurança (usuários e permissões)
-- Ideia: cada pessoa recebe só o acesso de que precisa (menor privilégio).
-- Execute como root. Troque as senhas antes de usar de verdade!
-- =====================================================================
USE recircuito;

CREATE USER IF NOT EXISTS 'recircuito_admin'@'localhost'    IDENTIFIED BY 'Troque@Admin1';
CREATE USER IF NOT EXISTS 'recircuito_operador'@'localhost' IDENTIFIED BY 'Troque@Oper1';
CREATE USER IF NOT EXISTS 'recircuito_consulta'@'localhost' IDENTIFIED BY 'Troque@Cons1';

-- Administrador: pode tudo dentro do banco recircuito
GRANT ALL PRIVILEGES ON recircuito.* TO 'recircuito_admin'@'localhost';

-- Operador: lê, insere e altera, mas NÃO apaga dados, e pode chamar as procedures
GRANT SELECT, INSERT, UPDATE, EXECUTE ON recircuito.* TO 'recircuito_operador'@'localhost';

-- Consulta (ex.: portal público): só enxerga o certificado, sem dados pessoais
GRANT SELECT ON recircuito.vw_certificado_publico TO 'recircuito_consulta'@'localhost';

-- Para conferir as permissões de cada usuário:
SHOW GRANTS FOR 'recircuito_operador'@'localhost';

-- ---------------------------------------------------------------------
-- Monitoramento (consultas úteis para o administrador)
-- ---------------------------------------------------------------------

-- Tamanho de cada tabela em MB
SELECT table_name,
       ROUND((data_length + index_length) / 1024 / 1024, 2) AS tamanho_mb
FROM information_schema.tables
WHERE table_schema = 'recircuito'
ORDER BY tamanho_mb DESC;

-- Quem está conectado e o que está executando agora
SHOW FULL PROCESSLIST;

-- Mudanças registradas na auditoria
SELECT * FROM log_auditoria ORDER BY id_log DESC LIMIT 20;
