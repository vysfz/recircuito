-- =====================================================================
-- ReCircuito - Arquivo 05: dados de teste (todos fictícios)
-- Os fatores de CO2 e os valores dos materiais são só ILUSTRATIVOS.
-- =====================================================================
USE recircuito;

INSERT INTO endereco (id_endereco, logradouro, numero, bairro, cidade, uf, cep) VALUES
(1, 'Rua Augusta',            '1500', 'Consolação',   'São Paulo', 'SP', '01304001'),
(2, 'Avenida Paulista',       '900',  'Bela Vista',   'São Paulo', 'SP', '01310100'),
(3, 'Rua Vergueiro',          '3000', 'Vila Mariana', 'São Paulo', 'SP', '04102000'),
(4, 'Rua Silva Bueno',        '1200', 'Ipiranga',     'São Paulo', 'SP', '04208000'),
(5, 'Avenida Jacu-Pêssego',   '5000', 'Itaquera',     'São Paulo', 'SP', '08260000'),
(6, 'Rua Domingos de Morais', '1800', 'Vila Mariana', 'São Paulo', 'SP', '04010100'),
(7, 'Rua Bresser',            '2000', 'Mooca',        'São Paulo', 'SP', '03053000');

-- Senhas fictícias (na aplicação real seriam hashes de bcrypt/argon2)
INSERT INTO usuario (id_usuario, nome, email, senha_hash, perfil) VALUES
(1, 'Admin ReCircuito',               'admin@recircuito.example',      'hash_ficticio_1', 'admin'),
(2, 'Tech Solutions Ltda',            'contato@techsolutions.example', 'hash_ficticio_2', 'gerador'),
(3, 'Escritório Paulista Contab.',    'ti@epcontab.example',           'hash_ficticio_3', 'gerador'),
(4, 'Mariana Souza',                  'mariana.souza@example.com',     'hash_ficticio_4', 'gerador'),
(5, 'EcoMetal Reciclagem Ltda',       'operacao@ecometal.example',     'hash_ficticio_5', 'reciclador'),
(6, 'Recicla Verde Eletrônicos S.A.', 'contato@reciclaverde.example',  'hash_ficticio_6', 'reciclador'),
(7, 'Carlos Operador',                'carlos@recircuito.example',     'hash_ficticio_7', 'operador');

INSERT INTO gerador (id_gerador, id_usuario, id_endereco, tipo_pessoa, cpf_cnpj) VALUES
(1, 2, 1, 'PJ', '11222333000181'),
(2, 3, 2, 'PJ', '45997418000153'),
(3, 4, 3, 'PF', '52998224725');

-- O reciclador 2 está com a licença VENCIDA de propósito (para testar o trigger)
INSERT INTO reciclador (id_reciclador, id_usuario, id_endereco, razao_social, cnpj, licenca_ambiental, validade_licenca) VALUES
(1, 5, 4, 'EcoMetal Reciclagem Ltda',       '12345678000195', 'CETESB-2025-0142', '2027-08-31'),
(2, 6, 5, 'Recicla Verde Eletrônicos S.A.', '98765432000110', 'CETESB-2023-0877', '2026-10-15');

INSERT INTO ponto_coleta (id_ponto, id_endereco, nome, capacidade_kg) VALUES
(1, 6, 'Ponto Vila Mariana', 500.00),
(2, 7, 'Ponto Mooca',        800.00);

INSERT INTO veiculo (id_veiculo, placa, capacidade_kg) VALUES
(1, 'ABC1D23', 1200.00),
(2, 'EFG4H56',  800.00);

INSERT INTO categoria_equipamento (id_categoria, nome, descricao, fator_co2_kg_por_kg) VALUES
(1, 'Smartphones',               'Celulares',                   20.0000),
(2, 'Notebooks',                 'Notebooks e ultrabooks',      15.0000),
(3, 'Monitores',                 'Monitores LCD/LED',            8.0000),
(4, 'Televisores',               'TVs LCD/LED',                  7.5000),
(5, 'Baterias',                  'Baterias de íon-lítio',        6.0000),
(6, 'Pequenos eletrodomésticos', 'Liquidificadores, ferros...',  4.0000);

INSERT INTO modelo_equipamento (id_modelo, id_categoria, marca, modelo, peso_medio_kg) VALUES
(1, 1, 'Samsung',  'Galaxy A54',           0.202),
(2, 1, 'Apple',    'iPhone 12',            0.164),
(3, 2, 'Dell',     'Latitude 5420',        1.500),
(4, 2, 'Lenovo',   'ThinkPad E14',         1.640),
(5, 3, 'LG',       '24MK430H',             3.200),
(6, 4, 'Samsung',  'TV LED 43 polegadas',  8.000),
(7, 5, 'Genérica', 'Bateria 18650',        0.047),
(8, 6, 'Philips',  'Liquidificador Daily', 1.800);

INSERT INTO material (id_material, nome, valor_kg, fator_co2_evitado_kg) VALUES
(1, 'Cobre',          45.00,     3.0000),
(2, 'Ouro',       450000.00, 11000.0000),
(3, 'Prata',        5500.00,   150.0000),
(4, 'Alumínio',        9.00,     9.0000),
(5, 'Plástico ABS',    3.50,     1.8000),
(6, 'Vidro',           0.30,     0.3000),
(7, 'Aço',             1.20,     1.5000),
(8, 'Lítio',         120.00,    15.0000);

-- Composição de cada modelo (percentual do peso)
INSERT INTO modelo_material (id_modelo, id_material, percentual_peso) VALUES
(1, 4, 20.00), (1, 6, 25.00), (1, 1, 8.00),
(2, 4, 30.00), (2, 6, 25.00), (2, 1, 6.00),
(3, 4, 25.00), (3, 5, 20.00), (3, 1, 10.00),
(4, 5, 25.00), (4, 7, 18.00), (4, 1, 9.00),
(5, 5, 40.00), (5, 6, 20.00), (5, 1, 5.00),
(6, 5, 30.00), (6, 6, 25.00), (6, 7, 12.00),
(7, 7, 20.00), (7, 8, 7.00),  (7, 1, 15.00),
(8, 5, 45.00), (8, 1, 12.00), (8, 7, 25.00);

INSERT INTO coleta (id_coleta, id_gerador, id_ponto, id_veiculo, data_agendada, data_realizada, status) VALUES
(1, 1, 1, 1,    '2026-10-05', '2026-10-05 10:30:00', 'realizada'),
(2, 2, 1, 1,    '2026-10-12', '2026-10-12 14:10:00', 'realizada'),
(3, 3, 2, 2,    '2026-11-02', '2026-11-02 09:20:00', 'realizada'),
(4, 1, 2, 2,    '2026-11-20', '2026-11-20 11:00:00', 'realizada'),
(5, 2, 1, 1,    '2026-12-05', NULL,                  'agendada'),
(6, 3, 2, NULL, '2026-11-10', NULL,                  'cancelada');

INSERT INTO item_coleta (id_item, id_coleta, id_modelo, quantidade, peso_kg, condicao) VALUES
(1,  1, 3,  10, 15.000, 'defeituoso'),
(2,  1, 5,   5, 16.000, 'sucata'),
(3,  2, 1,  20,  4.040, 'defeituoso'),
(4,  2, 7, 100,  4.700, 'sucata'),
(5,  2, 4,   6,  9.840, 'defeituoso'),
(6,  3, 6,   2, 16.000, 'sucata'),
(7,  3, 8,   4,  7.200, 'defeituoso'),
(8,  4, 2,  15,  2.460, 'defeituoso'),
(9,  4, 3,   8, 12.000, 'funcional'),
(10, 5, 1,   3,  0.606, 'defeituoso');   -- item de coleta ainda AGENDADA (usado nos testes)

-- Lote 1 (coleta 1): percorre todo o fluxo até o certificado
CALL sp_criar_lote(1, 1);
-- Lote 2 (coleta 2): fica "aberto" para os testes
CALL sp_criar_lote(1, 2);

UPDATE lote SET status = 'enviado' WHERE id_lote = 1;

INSERT INTO recuperacao_material (id_lote, id_material, peso_recuperado_kg) VALUES
(1, 1, 2.500),   -- Cobre
(1, 4, 3.000),   -- Alumínio
(1, 5, 9.000),   -- Plástico ABS
(1, 7, 5.000),   -- Aço
(1, 6, 4.000),   -- Vidro
(1, 8, 0.600),   -- Lítio
(1, 2, 0.005);   -- Ouro

UPDATE lote SET status = 'processado' WHERE id_lote = 1;
CALL sp_emitir_certificado(1);
