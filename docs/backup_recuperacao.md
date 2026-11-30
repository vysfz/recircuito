# Backup, recuperação e monitoramento - ReCircuito

## Backup
Um backup completo do banco é feito **todos os dias** com o `mysqldump` (inclui tabelas, dados, views, triggers e procedures):

```bash
mysqldump -u root -p --single-transaction --routines --triggers recircuito > recircuito_backup.sql
```

- Guardar os arquivos por 30 dias.
- Copiar o arquivo para **outro local** (outro servidor ou nuvem), para não perder tudo se o servidor falhar.
- Agendar a rotina no horário de menor uso (por exemplo 02:00, com `cron` no Linux ou Agendador de Tarefas no Windows).

## Recuperação
Para restaurar o banco a partir de um backup:

```bash
mysql -u root -p < recircuito_backup.sql
```

Como o backup é diário, no pior caso perde-se até 24 horas de dados (RPO de 24 h). Como melhoria futura, ativar os *binary logs* do MySQL permite recuperar até quase o momento da falha.

**Teste de restauração:** uma vez por mês, restaurar o backup em outro computador e conferir se as consultas de `06_consultas_relatorios.sql` funcionam.

## Segurança
- Três usuários com permissões diferentes (arquivo `07_seguranca.sql`): administrador, operador (não apaga dados) e consulta (só vê certificados).
- Senhas dos usuários da plataforma guardadas apenas como hash.
- Tabela `log_auditoria` registra as mudanças de status dos lotes.
- A consulta pública não mostra dados pessoais (LGPD).

## Monitoramento
- Tamanho de cada tabela e conexões ativas (consultas no final do `07_seguranca.sql`).
- Conferir `vw_licencas_a_vencer` toda semana.
- Conferir se o backup diário foi gerado.
