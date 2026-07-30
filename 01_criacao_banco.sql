-- ============================================================================
-- PROJETO SQL: ANALISE DE VENDAS E INDICADORES FINANCEIROS
-- Arquivo: 01_criacao_banco.sql
-- Autor: Frederico Leal
-- Banco: MySQL 8.0
-- ============================================================================

-- ATENCAO:
-- Este script apaga e recria somente as tabelas do banco portfolio_vendas.
-- Nao o execute em um banco que contenha dados importantes.

CREATE DATABASE IF NOT EXISTS portfolio_vendas
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE portfolio_vendas;

SET FOREIGN_KEY_CHECKS = 0;

DROP VIEW IF EXISTS vw_kpis_mensais;
DROP VIEW IF EXISTS vw_resumo_pedidos;
DROP VIEW IF EXISTS vw_detalhes_vendas;

DROP TABLE IF EXISTS pagamentos;
DROP TABLE IF EXISTS itens_pedido;
DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS produtos;
DROP TABLE IF EXISTS categorias;
DROP TABLE IF EXISTS clientes;

SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------------------------------------------------------------
-- TABELA: clientes
-- ---------------------------------------------------------------------------
CREATE TABLE clientes (
    id_cliente INT UNSIGNED AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    cidade VARCHAR(80) NOT NULL,
    estado CHAR(2) NOT NULL,
    data_cadastro DATE NOT NULL,

    CONSTRAINT pk_clientes PRIMARY KEY (id_cliente),
    CONSTRAINT uq_clientes_email UNIQUE (email),
    CONSTRAINT ck_clientes_estado CHECK (CHAR_LENGTH(estado) = 2)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------------
-- TABELA: categorias
-- ---------------------------------------------------------------------------
CREATE TABLE categorias (
    id_categoria SMALLINT UNSIGNED AUTO_INCREMENT,
    nome VARCHAR(60) NOT NULL,
    descricao VARCHAR(255),

    CONSTRAINT pk_categorias PRIMARY KEY (id_categoria),
    CONSTRAINT uq_categorias_nome UNIQUE (nome)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------------
-- TABELA: produtos
-- ---------------------------------------------------------------------------
CREATE TABLE produtos (
    id_produto INT UNSIGNED AUTO_INCREMENT,
    sku VARCHAR(20) NOT NULL,
    nome VARCHAR(120) NOT NULL,
    id_categoria SMALLINT UNSIGNED NOT NULL,
    preco_venda DECIMAL(10, 2) NOT NULL,
    custo_unitario DECIMAL(10, 2) NOT NULL,
    estoque_atual INT UNSIGNED NOT NULL DEFAULT 0,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT pk_produtos PRIMARY KEY (id_produto),
    CONSTRAINT uq_produtos_sku UNIQUE (sku),
    CONSTRAINT ck_produtos_preco CHECK (preco_venda > 0),
    CONSTRAINT ck_produtos_custo CHECK (custo_unitario >= 0),
    CONSTRAINT fk_produtos_categorias
        FOREIGN KEY (id_categoria)
        REFERENCES categorias (id_categoria)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------------
-- TABELA: pedidos
-- ---------------------------------------------------------------------------
CREATE TABLE pedidos (
    id_pedido INT UNSIGNED AUTO_INCREMENT,
    id_cliente INT UNSIGNED NOT NULL,
    data_pedido DATE NOT NULL,
    status_pedido VARCHAR(20) NOT NULL,
    canal_venda VARCHAR(20) NOT NULL,

    CONSTRAINT pk_pedidos PRIMARY KEY (id_pedido),
    CONSTRAINT ck_pedidos_status
        CHECK (status_pedido IN ('concluido', 'cancelado', 'pendente')),
    CONSTRAINT ck_pedidos_canal
        CHECK (canal_venda IN ('site', 'aplicativo', 'marketplace')),
    CONSTRAINT fk_pedidos_clientes
        FOREIGN KEY (id_cliente)
        REFERENCES clientes (id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------------
-- TABELA: itens_pedido
-- ---------------------------------------------------------------------------
CREATE TABLE itens_pedido (
    id_item BIGINT UNSIGNED AUTO_INCREMENT,
    id_pedido INT UNSIGNED NOT NULL,
    id_produto INT UNSIGNED NOT NULL,
    quantidade SMALLINT UNSIGNED NOT NULL,
    preco_unitario DECIMAL(10, 2) NOT NULL,
    desconto_percentual DECIMAL(5, 2) NOT NULL DEFAULT 0,

    CONSTRAINT pk_itens_pedido PRIMARY KEY (id_item),
    CONSTRAINT uq_itens_pedido_produto UNIQUE (id_pedido, id_produto),
    CONSTRAINT ck_itens_quantidade CHECK (quantidade > 0),
    CONSTRAINT ck_itens_preco CHECK (preco_unitario > 0),
    CONSTRAINT ck_itens_desconto
        CHECK (desconto_percentual BETWEEN 0 AND 100),
    CONSTRAINT fk_itens_pedidos
        FOREIGN KEY (id_pedido)
        REFERENCES pedidos (id_pedido)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_itens_produtos
        FOREIGN KEY (id_produto)
        REFERENCES produtos (id_produto)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------------
-- TABELA: pagamentos
-- O projeto considera um pagamento por pedido.
-- ---------------------------------------------------------------------------
CREATE TABLE pagamentos (
    id_pagamento INT UNSIGNED AUTO_INCREMENT,
    id_pedido INT UNSIGNED NOT NULL,
    forma_pagamento VARCHAR(20) NOT NULL,
    valor_pago DECIMAL(12, 2) NOT NULL,
    status_pagamento VARCHAR(20) NOT NULL,
    data_pagamento DATE,

    CONSTRAINT pk_pagamentos PRIMARY KEY (id_pagamento),
    CONSTRAINT uq_pagamentos_pedido UNIQUE (id_pedido),
    CONSTRAINT ck_pagamentos_forma
        CHECK (
            forma_pagamento IN (
                'pix',
                'cartao_credito',
                'cartao_debito',
                'boleto'
            )
        ),
    CONSTRAINT ck_pagamentos_valor CHECK (valor_pago >= 0),
    CONSTRAINT ck_pagamentos_status
        CHECK (
            status_pagamento IN ('aprovado', 'estornado', 'aguardando')
        ),
    CONSTRAINT fk_pagamentos_pedidos
        FOREIGN KEY (id_pedido)
        REFERENCES pedidos (id_pedido)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------------
-- INDICES PARA CONSULTAS FREQUENTES
-- ---------------------------------------------------------------------------
CREATE INDEX idx_clientes_estado
    ON clientes (estado);

CREATE INDEX idx_produtos_categoria
    ON produtos (id_categoria);

CREATE INDEX idx_pedidos_data
    ON pedidos (data_pedido);

CREATE INDEX idx_pedidos_status_data
    ON pedidos (status_pedido, data_pedido);

CREATE INDEX idx_pedidos_cliente
    ON pedidos (id_cliente);

CREATE INDEX idx_itens_produto
    ON itens_pedido (id_produto);

CREATE INDEX idx_pagamentos_status
    ON pagamentos (status_pagamento);

SELECT 'Estrutura criada com sucesso.' AS mensagem;
