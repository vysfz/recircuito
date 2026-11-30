-- =====================================================================
-- ReCircuito - Arquivo 01: criar o banco e as tabelas (MySQL 8.0+)
-- Dica: PRIMARY KEY = identificador único da linha.
--       FOREIGN KEY = liga uma tabela a outra (evita dado "solto").
-- =====================================================================

DROP DATABASE IF EXISTS recircuito;
CREATE DATABASE recircuito CHARACTER SET utf8mb4;
USE recircuito;

-- ---------- Cadastros ----------

CREATE TABLE endereco (
  id_endereco INT AUTO_INCREMENT PRIMARY KEY,
  logradouro  VARCHAR(150) NOT NULL,
  numero      VARCHAR(10),
  bairro      VARCHAR(80)  NOT NULL,
  cidade      VARCHAR(80)  NOT NULL,
  uf          CHAR(2)      NOT NULL,
  cep         CHAR(8)      NOT NULL,
  latitude    DECIMAL(9,6),
  longitude   DECIMAL(9,6)
);

CREATE TABLE usuario (
  id_usuario INT AUTO_INCREMENT PRIMARY KEY,
  nome       VARCHAR(120) NOT NULL,
  email      VARCHAR(150) NOT NULL UNIQUE,
  senha_hash VARCHAR(255) NOT NULL,   -- nunca guardar senha em texto puro
  perfil     ENUM('admin','gerador','reciclador','operador') NOT NULL,
  ativo      BOOLEAN  DEFAULT TRUE,
  criado_em  DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE gerador (
  id_gerador  INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario  INT NOT NULL UNIQUE,    -- UNIQUE: cada usuário é no máximo um gerador (1:1)
  id_endereco INT NOT NULL,
  tipo_pessoa ENUM('PF','PJ') NOT NULL,
  cpf_cnpj    VARCHAR(14) NOT NULL UNIQUE,
  FOREIGN KEY (id_usuario)  REFERENCES usuario(id_usuario),
  FOREIGN KEY (id_endereco) REFERENCES endereco(id_endereco)
);

CREATE TABLE reciclador (
  id_reciclador     INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario        INT NOT NULL UNIQUE,
  id_endereco       INT NOT NULL,
  razao_social      VARCHAR(150) NOT NULL,
  cnpj              CHAR(14) NOT NULL UNIQUE,
  licenca_ambiental VARCHAR(50) NOT NULL,
  validade_licenca  DATE NOT NULL,
  FOREIGN KEY (id_usuario)  REFERENCES usuario(id_usuario),
  FOREIGN KEY (id_endereco) REFERENCES endereco(id_endereco)
);

CREATE TABLE ponto_coleta (
  id_ponto      INT AUTO_INCREMENT PRIMARY KEY,
  id_endereco   INT NOT NULL,
  nome          VARCHAR(100) NOT NULL,
  capacidade_kg DECIMAL(10,2) NOT NULL,
  ativo         BOOLEAN DEFAULT TRUE,
  FOREIGN KEY (id_endereco) REFERENCES endereco(id_endereco)
);

CREATE TABLE veiculo (
  id_veiculo    INT AUTO_INCREMENT PRIMARY KEY,
  placa         CHAR(7) NOT NULL UNIQUE,
  capacidade_kg DECIMAL(10,2) NOT NULL,
  ativo         BOOLEAN DEFAULT TRUE
);

-- ---------- Catálogo ----------

CREATE TABLE categoria_equipamento (
  id_categoria        INT AUTO_INCREMENT PRIMARY KEY,
  nome                VARCHAR(80) NOT NULL UNIQUE,
  descricao           VARCHAR(255),
  fator_co2_kg_por_kg DECIMAL(8,4) NOT NULL   -- CO2 evitado por kg descartado
);

CREATE TABLE modelo_equipamento (
  id_modelo     INT AUTO_INCREMENT PRIMARY KEY,
  id_categoria  INT NOT NULL,
  marca         VARCHAR(60)  NOT NULL,
  modelo        VARCHAR(100) NOT NULL,
  peso_medio_kg DECIMAL(8,3) NOT NULL,
  UNIQUE (marca, modelo),
  FOREIGN KEY (id_categoria) REFERENCES categoria_equipamento(id_categoria)
);

CREATE TABLE material (
  id_material          INT AUTO_INCREMENT PRIMARY KEY,
  nome                 VARCHAR(60) NOT NULL UNIQUE,
  valor_kg             DECIMAL(12,2) NOT NULL,   -- valor de mercado estimado (R$/kg)
  fator_co2_evitado_kg DECIMAL(10,4) NOT NULL    -- CO2 evitado por kg recuperado
);

-- Tabela associativa: um modelo tem vários materiais e um material está em vários modelos (N:N)
CREATE TABLE modelo_material (
  id_modelo       INT NOT NULL,
  id_material     INT NOT NULL,
  percentual_peso DECIMAL(5,2) NOT NULL CHECK (percentual_peso > 0 AND percentual_peso <= 100),
  PRIMARY KEY (id_modelo, id_material),
  FOREIGN KEY (id_modelo)   REFERENCES modelo_equipamento(id_modelo),
  FOREIGN KEY (id_material) REFERENCES material(id_material)
);

-- ---------- Operação ----------

CREATE TABLE coleta (
  id_coleta      INT AUTO_INCREMENT PRIMARY KEY,
  id_gerador     INT NOT NULL,
  id_ponto       INT NOT NULL,
  id_veiculo     INT,
  data_agendada  DATE NOT NULL,
  data_realizada DATETIME,
  status         ENUM('agendada','realizada','cancelada') NOT NULL DEFAULT 'agendada',
  FOREIGN KEY (id_gerador) REFERENCES gerador(id_gerador),
  FOREIGN KEY (id_ponto)   REFERENCES ponto_coleta(id_ponto),
  FOREIGN KEY (id_veiculo) REFERENCES veiculo(id_veiculo)
);

CREATE TABLE item_coleta (
  id_item    INT AUTO_INCREMENT PRIMARY KEY,
  id_coleta  INT NOT NULL,
  id_modelo  INT NOT NULL,
  quantidade INT NOT NULL CHECK (quantidade > 0),
  peso_kg    DECIMAL(10,3) NOT NULL CHECK (peso_kg > 0),   -- peso total da linha
  condicao   ENUM('funcional','defeituoso','sucata') NOT NULL,
  FOREIGN KEY (id_coleta) REFERENCES coleta(id_coleta),
  FOREIGN KEY (id_modelo) REFERENCES modelo_equipamento(id_modelo)
);

CREATE TABLE lote (
  id_lote       INT AUTO_INCREMENT PRIMARY KEY,
  id_reciclador INT NOT NULL,
  criado_em     DATETIME DEFAULT CURRENT_TIMESTAMP,
  status        ENUM('aberto','enviado','processado','certificado') NOT NULL DEFAULT 'aberto',
  FOREIGN KEY (id_reciclador) REFERENCES reciclador(id_reciclador)
);

-- Tabela associativa entre lote e item (N:N). UNIQUE(id_item): um item só entra em um lote.
CREATE TABLE lote_item (
  id_lote INT NOT NULL,
  id_item INT NOT NULL UNIQUE,
  PRIMARY KEY (id_lote, id_item),
  FOREIGN KEY (id_lote) REFERENCES lote(id_lote),
  FOREIGN KEY (id_item) REFERENCES item_coleta(id_item)
);

CREATE TABLE recuperacao_material (
  id_lote            INT NOT NULL,
  id_material        INT NOT NULL,
  peso_recuperado_kg DECIMAL(10,3) NOT NULL CHECK (peso_recuperado_kg > 0),
  PRIMARY KEY (id_lote, id_material),
  FOREIGN KEY (id_lote)     REFERENCES lote(id_lote),
  FOREIGN KEY (id_material) REFERENCES material(id_material)
);

CREATE TABLE certificado (
  id_certificado INT AUTO_INCREMENT PRIMARY KEY,
  id_lote        INT NOT NULL UNIQUE,      -- 1 certificado por lote (1:1)
  codigo         VARCHAR(40) NOT NULL UNIQUE,
  emitido_em     DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_lote) REFERENCES lote(id_lote)
);

-- ---------- Auditoria (preenchida automaticamente por trigger) ----------

CREATE TABLE log_auditoria (
  id_log       INT AUTO_INCREMENT PRIMARY KEY,
  tabela       VARCHAR(60) NOT NULL,
  id_registro  INT NOT NULL,
  acao         VARCHAR(30) NOT NULL,
  valor_antigo VARCHAR(50),
  valor_novo   VARCHAR(50),
  usuario_db   VARCHAR(120),
  data_hora    DATETIME DEFAULT CURRENT_TIMESTAMP
);
