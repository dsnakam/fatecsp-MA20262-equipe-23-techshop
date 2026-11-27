-- =============================================================
-- techshop_ddl.sql -- estrutura do banco techshop (Etapa 5)
-- Compatível com MySQL 8 (ver Apêndice B do guia).
-- Ordem: primeiro as tabelas "pai" (sem FK), depois as "filhas".
-- Filial vira Lojista, Vendas vira Pedidos
-- =============================================================
PRAGMA foreign_keys = ON; -- SQLite: liga a verificação de FK
-- Recriação limpa: apaga na ordem inversa das dependências
DROP TABLE IF EXISTS item_cupom;
DROP TABLE IF EXISTS cupom;
DROP TABLE IF EXISTS meta_mensal;
DROP TABLE IF EXISTS clima_diario;
DROP TABLE IF EXISTS produto;
DROP TABLE IF EXISTS lojista;
DROP TABLE IF EXISTS calendario;
DROP TABLE IF EXISTS stg_pedidos;
DROP TABLE IF EXISTS stg_produto;
DROP TABLE IF EXISTS stg_lojista;
DROP TABLE IF EXISTS stg_metas;
-- -------------------------------------------------------------
-- 1) Dimensões / cadastros
-- -------------------------------------------------------------
CREATE TABLE lojista (
cod_lojista CHAR(3) NOT NULL,
nome VARCHAR(40) NOT NULL,
cidade VARCHAR(40) NOT NULL,
razao_social VARCHAR(40) NOT NULL,
CONSTRAINT pk_lojista PRIMARY KEY (cod_lojista)
);
CREATE TABLE produto (
cod_produto CHAR(6) NOT NULL,
nome VARCHAR(40) NOT NULL,
categoria VARCHAR(10) NOT NULL,
preco_ref DECIMAL(6,2) NOT NULL,
custo DECIMAL(6,2) NOT NULL,
CONSTRAINT pk_produto PRIMARY KEY (cod_produto),
CONSTRAINT ck_produto_categoria
CHECK (categoria IN ('Áudio', 'Armazenamento', 'Periféricos', 'Redes', 'Dispositivos', 'Acessórios')),
CONSTRAINT ck_produto_valores CHECK (preco_ref > 0 AND custo >= 0)
);
CREATE TABLE calendario (
data DATE NOT NULL,
ano INT NOT NULL,
mes INT NOT NULL,
nome_mes VARCHAR(10) NOT NULL,
ano_mes CHAR(7) NOT NULL,
mes_inicio DATE NOT NULL,
trimestre CHAR(2) NOT NULL,
dia_semana INT NOT NULL, -- 1 = segunda ... 7 = domingo
nome_dia VARCHAR(15) NOT NULL,
fim_de_semana CHAR(3) NOT NULL, -- 'Sim' / 'Não'
feriado CHAR(3) NOT NULL, -- 'Sim' / 'Não'
CONSTRAINT pk_calendario PRIMARY KEY (data)
);

-- -------------------------------------------------------------
-- 2) Fatos
-- -------------------------------------------------------------
CREATE TABLE cupom (
id_cupom VARCHAR(12) NOT NULL,
cod_lojista CHAR(3) NOT NULL,
data_pedidos DATE NOT NULL,
hora_pedidos TIME NOT NULL,
pagamento VARCHAR(15),
canal VARCHAR(10),
CONSTRAINT pk_cupom PRIMARY KEY (id_cupom),
CONSTRAINT fk_cupom_lojista FOREIGN KEY (cod_lojista)
REFERENCES lojista (cod_lojista),
CONSTRAINT fk_cupom_calendario FOREIGN KEY (data_pedidos)
REFERENCES calendario (data)
);
CREATE TABLE item_cupom (
id_cupom VARCHAR(12) NOT NULL,
cod_produto CHAR(6) NOT NULL,
quantidade INT NOT NULL,
valor_unit DECIMAL(6,2) NOT NULL,
desconto DECIMAL(6,2) NOT NULL DEFAULT 0,
CONSTRAINT pk_item_cupom PRIMARY KEY (id_cupom, cod_produto),
CONSTRAINT fk_item_cupom FOREIGN KEY (id_cupom)
REFERENCES cupom (id_cupom),
CONSTRAINT fk_item_produto FOREIGN KEY (cod_produto)
REFERENCES produto (cod_produto),
CONSTRAINT ck_item_quantidade CHECK (quantidade > 0),
CONSTRAINT ck_item_valores CHECK (valor_unit > 0 AND desconto >= 0)
);
CREATE TABLE meta_mensal (cod_lojista CHAR(3) NOT NULL,
ano_mes CHAR(7) NOT NULL, -- '2026-03'
meta DECIMAL(10,2) NOT NULL,
CONSTRAINT pk_meta_mensal PRIMARY KEY (cod_lojista, ano_mes),
CONSTRAINT fk_meta_lojista FOREIGN KEY (cod_lojista)
REFERENCES lojista (cod_lojista)
);
-- Reservada para a Etapa 6 (API Open-Meteo)
CREATE TABLE clima_diario (
cidade VARCHAR(40) NOT NULL,
data_ref DATE NOT NULL,
temp_max DECIMAL(4,1),
temp_min DECIMAL(4,1),
precipitacao DECIMAL(5,1),
CONSTRAINT pk_clima_diario PRIMARY KEY (cidade, data_ref)
);
-- -------------------------------------------------------------
-- 3) Índices nas chaves estrangeiras (JOINs mais rápidos)
-- -------------------------------------------------------------
CREATE INDEX ix_cupom_lojista_data ON cupom (cod_lojista, data_pedidos);
CREATE INDEX ix_cupom_data ON cupom (data_pedidos);
CREATE INDEX ix_item_produto ON item_cupom (cod_produto);
CREATE INDEX ix_calendario_mes ON calendario (ano_mes);
-- -------------------------------------------------------------
-- 4) Staging: recebem os CSVs exatamente como vieram (só TEXT)
-- Mesma ordem de colunas dos CSVs exportados da Etapa 2.
-- -------------------------------------------------------------
CREATE TABLE stg_pedidos (
ID_Pedido TEXT, Data_Pedido TEXT, Mes_Inicio TEXT, Cod_Lojista TEXT, Cod_Produto TEXT, UF TEXT,
Quantidade TEXT, Valor_Unitario TEXT, Desconto TEXT, Valor_Bruto TEXT,
Valor_Liquido TEXT, Valor_Afetado TEXT, Status TEXT, Motivo TEXT, CEP TEXT, Cidade TEXT, Canal TEXT, Dias_Despacho TEXT,
Arquivo_Origem TEXT, Linha_Origem TEXT
);
CREATE TABLE stg_produto (
Cod_Produto TEXT, Produto TEXT, Categoria TEXT, Preco_Ref TEXT, Custo TEXT
);
CREATE TABLE stg_lojista (
Cod_Lojista TEXT, Lojista TEXT, Razao_Social TEXT, Cidade TEXT, UF TEXT
);
CREATE TABLE stg_metas (
Cod_Lojista TEXT, Mes_Inicio TEXT, Limite_Cancelamento TEXT, Limite_Devolucao TEXT
);