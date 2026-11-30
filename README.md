# ReCircuito - Rastreabilidade e Logística Reversa de Lixo Eletrônico

Projeto A3 de Banco de Dados (Universidade Anhembi Morumbi) - tema: **Soluções em Banco de Dados para Sustentabilidade** (Economia Circular de Resíduos Eletrônicos).

## O que o banco faz
Acompanha o caminho do lixo eletrônico: gerador, coleta, lote, reciclador, materiais recuperados e certificado de descarte. Calcula kg desviados, valor dos materiais e CO2 evitado.

## Arquivos (rodar nesta ordem, um por vez)
```
sql/
  01_schema.sql               cria o banco e as 17 tabelas
  02_indices_views.sql        3 índices e 5 views
  03_triggers.sql             4 triggers
  04_procedures.sql           3 procedures (2 com transação)
  05_dados_teste.sql          dados fictícios
  06_consultas_relatorios.sql 9 consultas de relatório
  07_seguranca.sql            usuários, permissões e monitoramento
  08_testes_regras.sql        testes (rodar linha por linha; dão erro de propósito)
docs/
  backup_recuperacao.md       backup, recuperação e monitoramento
  der/                        DER em PNG, SVG e PDF
```

## Como executar (MySQL 8.0.20 ou mais novo)
No MySQL Workbench: abra cada arquivo (File > Open SQL Script) e execute com o ícone do raio, na ordem numérica.

## Aviso
Dados de teste, fatores de CO2 e valores de materiais são fictícios/ilustrativos.
