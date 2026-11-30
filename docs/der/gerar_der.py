import subprocess

# (tabela, cor_cabecalho, [(coluna, marcas)])
T = {
 "endereco": ("#546E7A", [("id_endereco","PK"),("logradouro",""),("numero",""),("bairro",""),("cidade",""),("uf",""),("cep",""),("latitude",""),("longitude","")]),
 "usuario": ("#546E7A", [("id_usuario","PK"),("nome",""),("email","UQ"),("senha_hash",""),("perfil",""),("ativo",""),("criado_em","")]),
 "gerador": ("#1E88E5", [("id_gerador","PK"),("id_usuario","FK UQ"),("id_endereco","FK"),("tipo_pessoa",""),("cpf_cnpj","UQ")]),
 "reciclador": ("#1E88E5", [("id_reciclador","PK"),("id_usuario","FK UQ"),("id_endereco","FK"),("razao_social",""),("cnpj","UQ"),("licenca_ambiental",""),("validade_licenca","")]),
 "ponto_coleta": ("#1E88E5", [("id_ponto","PK"),("id_endereco","FK"),("nome",""),("capacidade_kg",""),("ativo","")]),
 "veiculo": ("#1E88E5", [("id_veiculo","PK"),("placa","UQ"),("capacidade_kg",""),("ativo","")]),
 "categoria_equipamento": ("#43A047", [("id_categoria","PK"),("nome","UQ"),("descricao",""),("fator_co2_kg_por_kg","")]),
 "modelo_equipamento": ("#43A047", [("id_modelo","PK"),("id_categoria","FK"),("marca",""),("modelo",""),("peso_medio_kg","")]),
 "material": ("#43A047", [("id_material","PK"),("nome","UQ"),("valor_kg",""),("fator_co2_evitado_kg","")]),
 "modelo_material": ("#43A047", [("id_modelo","PK FK"),("id_material","PK FK"),("percentual_peso","")]),
 "coleta": ("#FB8C00", [("id_coleta","PK"),("id_gerador","FK"),("id_ponto","FK"),("id_veiculo","FK"),("data_agendada",""),("data_realizada",""),("status","")]),
 "item_coleta": ("#FB8C00", [("id_item","PK"),("id_coleta","FK"),("id_modelo","FK"),("quantidade",""),("peso_kg",""),("condicao","")]),
 "lote": ("#E53935", [("id_lote","PK"),("id_reciclador","FK"),("criado_em",""),("status","")]),
 "lote_item": ("#E53935", [("id_lote","PK FK"),("id_item","PK FK UQ")]),
 "recuperacao_material": ("#E53935", [("id_lote","PK FK"),("id_material","PK FK"),("peso_recuperado_kg","")]),
 "certificado": ("#E53935", [("id_certificado","PK"),("id_lote","FK UQ"),("codigo","UQ"),("emitido_em","")]),
 "log_auditoria": ("#8E24AA", [("id_log","PK"),("tabela",""),("id_registro",""),("acao",""),("valor_antigo",""),("valor_novo",""),("usuario_db",""),("data_hora","")]),
}

# (filha, pai, tipo)  tipo: "n1" = N:1 ; "11" = 1:1
E = [
 ("gerador","usuario","11"),("gerador","endereco","n1"),
 ("reciclador","usuario","11"),("reciclador","endereco","n1"),
 ("ponto_coleta","endereco","n1"),
 ("coleta","gerador","n1"),("coleta","ponto_coleta","n1"),("coleta","veiculo","n1"),
 ("item_coleta","coleta","n1"),("item_coleta","modelo_equipamento","n1"),
 ("modelo_equipamento","categoria_equipamento","n1"),
 ("modelo_material","modelo_equipamento","n1"),("modelo_material","material","n1"),
 ("lote","reciclador","n1"),
 ("lote_item","lote","n1"),("lote_item","item_coleta","11"),
 ("recuperacao_material","lote","n1"),("recuperacao_material","material","n1"),
 ("certificado","lote","11"),
]

def node(nome, cor, cols):
    linhas = [f'<TR><TD COLSPAN="2" BGCOLOR="{cor}"><FONT COLOR="white" POINT-SIZE="13"><B>{nome}</B></FONT></TD></TR>']
    for c, m in cols:
        b = "<B>%s</B>" % c if "PK" in m else c
        marca = f'<FONT POINT-SIZE="9" COLOR="#555555">{m}</FONT>' if m else ' '
        linhas.append(f'<TR><TD ALIGN="LEFT" BGCOLOR="#FAFAFA">{b}</TD><TD ALIGN="RIGHT" BGCOLOR="#FAFAFA">{marca}</TD></TR>')
    tbl = '<<TABLE BORDER="1" CELLBORDER="0" CELLSPACING="0" CELLPADDING="3" COLOR="#555555">' + "".join(linhas) + '</TABLE>>'
    return f'  {nome} [label={tbl}];\n'

dot = ['digraph DER {\n  graph [rankdir=TB, splines=true, nodesep=0.55, ranksep=0.9, pad=0.3, fontname="Helvetica", labelloc=t, fontsize=20, label="ReCircuito - Diagrama Entidade-Relacionamento (modelo lógico, 3ª FN)"];\n',
       '  node [shape=plain, fontname="Helvetica", fontsize=11];\n  edge [color="#444444", arrowsize=0.9, fontname="Helvetica", fontsize=9];\n']
for n,(cor,cols) in T.items():
    dot.append(node(n,cor,cols))
for f,p,t in E:
    # cauda na filha (muitos), cabeça no pai (um)
    tail = "teetee" if t=="11" else "crowodot"
    head = "teetee"
    dot.append(f'  {f} -> {p} [dir=both, arrowtail={tail}, arrowhead={head}];\n')
dot.append('  { rank=same; endereco; usuario; }\n')
dot.append('  { rank=same; gerador; reciclador; ponto_coleta; veiculo; categoria_equipamento; }\n')
dot.append('}\n')
open("der.dot","w",encoding="utf-8").write("".join(dot))
for fmt,extra in (("png",["-Gdpi=170"]),("svg",[]),("pdf",[])):
    subprocess.run(["dot",f"-T{fmt}",*extra,"der.dot","-o",f"DER_ReCircuito.{fmt}"],check=True)
print("ok")
