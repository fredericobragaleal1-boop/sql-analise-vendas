-- ============================================================================
-- PROJETO SQL: ANALISE DE VENDAS E INDICADORES FINANCEIROS
-- Arquivo: 02_insercao_dados.sql
-- Dados totalmente ficticios para fins educacionais.
-- ============================================================================

USE portfolio_vendas;

START TRANSACTION;

-- ---------------------------------------------------------------------------
-- CATEGORIAS
-- ---------------------------------------------------------------------------
INSERT INTO categorias (id_categoria, nome, descricao) VALUES
    (1, 'Eletronicos', 'Dispositivos e equipamentos eletronicos'),
    (2, 'Informatica', 'Produtos para computadores e produtividade'),
    (3, 'Escritorio', 'Itens para trabalho e organizacao'),
    (4, 'Casa', 'Utilidades e conforto para o lar'),
    (5, 'Fitness', 'Produtos para treino e atividade fisica'),
    (6, 'Acessorios', 'Acessorios pessoais e para dispositivos');

-- ---------------------------------------------------------------------------
-- PRODUTOS
-- ---------------------------------------------------------------------------
INSERT INTO produtos (
    id_produto,
    sku,
    nome,
    id_categoria,
    preco_venda,
    custo_unitario,
    estoque_atual,
    ativo
) VALUES
    (1,  'ELE-001', 'Fone Bluetooth Pulse',          1, 189.90, 105.00, 42, TRUE),
    (2,  'ELE-002', 'Caixa de Som Compacta',         1, 249.90, 142.00, 18, TRUE),
    (3,  'ELE-003', 'Smartwatch Active',              1, 399.90, 238.00, 12, TRUE),
    (4,  'ELE-004', 'Carregador Portatil 10000mAh',   1, 159.90,  87.00,  8, TRUE),
    (5,  'INF-001', 'Mouse Sem Fio Precision',        2, 119.90,  58.00, 35, TRUE),
    (6,  'INF-002', 'Teclado Mecanico Compacto',      2, 329.90, 188.00, 14, TRUE),
    (7,  'INF-003', 'Webcam Full HD',                 2, 279.90, 154.00,  9, TRUE),
    (8,  'INF-004', 'Hub USB-C 6 em 1',               2, 219.90, 124.00, 22, TRUE),
    (9,  'ESC-001', 'Caderno Executivo',              3,  49.90,  18.00, 67, TRUE),
    (10, 'ESC-002', 'Luminaria de Mesa LED',          3, 139.90,  69.00, 16, TRUE),
    (11, 'ESC-003', 'Suporte Ergonomico para Laptop', 3, 179.90,  91.00, 11, TRUE),
    (12, 'ESC-004', 'Organizador de Mesa',            3,  79.90,  31.00, 28, TRUE),
    (13, 'CAS-001', 'Garrafa Termica 1L',             4, 129.90,  62.00, 30, TRUE),
    (14, 'CAS-002', 'Kit de Potes Hermeticos',        4, 169.90,  82.00, 19, TRUE),
    (15, 'CAS-003', 'Difusor de Aromas',              4, 149.90,  73.00,  7, TRUE),
    (16, 'CAS-004', 'Luminaria Inteligente',          4, 199.90, 112.00, 13, TRUE),
    (17, 'FIT-001', 'Kit Faixas Elasticas',           5,  89.90,  36.00, 45, TRUE),
    (18, 'FIT-002', 'Tapete de Treino Premium',       5, 159.90,  78.00, 21, TRUE),
    (19, 'FIT-003', 'Roda Abdominal',                 5, 109.90,  49.00,  6, TRUE),
    (20, 'FIT-004', 'Corda de Pular Ajustavel',       5,  69.90,  27.00, 50, TRUE),
    (21, 'ACE-001', 'Mochila Executiva',              6, 259.90, 139.00, 17, TRUE),
    (22, 'ACE-002', 'Capa para Notebook 15 Polegadas',6,  99.90,  41.00, 32, TRUE),
    (23, 'ACE-003', 'Suporte Veicular para Celular',  6,  79.90,  33.00, 25, TRUE),
    (24, 'ACE-004', 'Cabo USB-C Reforcado',           6,  59.90,  19.00, 70, TRUE);

-- ---------------------------------------------------------------------------
-- CLIENTES
-- ---------------------------------------------------------------------------
INSERT INTO clientes (
    id_cliente,
    nome,
    email,
    cidade,
    estado,
    data_cadastro
) VALUES
    (1,  'Ana Martins',       'ana.martins@example.com',       'Nova Friburgo',  'RJ', '2025-10-12'),
    (2,  'Bruno Almeida',     'bruno.almeida@example.com',     'Rio de Janeiro', 'RJ', '2025-11-03'),
    (3,  'Carla Souza',       'carla.souza@example.com',       'Niteroi',        'RJ', '2025-11-18'),
    (4,  'Diego Ferreira',    'diego.ferreira@example.com',    'Sao Paulo',      'SP', '2025-12-02'),
    (5,  'Eduarda Lima',      'eduarda.lima@example.com',      'Campinas',       'SP', '2025-12-11'),
    (6,  'Felipe Rocha',      'felipe.rocha@example.com',      'Belo Horizonte', 'MG', '2025-12-20'),
    (7,  'Gabriela Santos',   'gabriela.santos@example.com',   'Petropolis',      'RJ', '2026-01-05'),
    (8,  'Henrique Costa',    'henrique.costa@example.com',    'Vitoria',        'ES', '2026-01-08'),
    (9,  'Isabela Ribeiro',   'isabela.ribeiro@example.com',   'Curitiba',       'PR', '2026-01-14'),
    (10, 'Joao Oliveira',     'joao.oliveira@example.com',     'Nova Friburgo',  'RJ', '2026-01-19'),
    (11, 'Karen Araujo',      'karen.araujo@example.com',      'Teresopolis',     'RJ', '2026-01-25'),
    (12, 'Lucas Barros',      'lucas.barros@example.com',      'Sao Paulo',      'SP', '2026-02-01'),
    (13, 'Mariana Nunes',     'mariana.nunes@example.com',     'Juiz de Fora',   'MG', '2026-02-04'),
    (14, 'Nicolas Gomes',     'nicolas.gomes@example.com',     'Niteroi',        'RJ', '2026-02-09'),
    (15, 'Olivia Castro',     'olivia.castro@example.com',     'Campinas',       'SP', '2026-02-15'),
    (16, 'Paulo Mendes',      'paulo.mendes@example.com',      'Rio de Janeiro', 'RJ', '2026-02-20'),
    (17, 'Quezia Freitas',    'quezia.freitas@example.com',    'Vila Velha',     'ES', '2026-03-02'),
    (18, 'Rafael Moreira',    'rafael.moreira@example.com',    'Curitiba',       'PR', '2026-03-07'),
    (19, 'Sabrina Teixeira',  'sabrina.teixeira@example.com',  'Nova Friburgo',  'RJ', '2026-03-12'),
    (20, 'Thiago Cardoso',    'thiago.cardoso@example.com',    'Belo Horizonte', 'MG', '2026-03-18'),
    (21, 'Ursula Moraes',     'ursula.moraes@example.com',     'Sao Paulo',      'SP', '2026-03-23'),
    (22, 'Vinicius Lopes',    'vinicius.lopes@example.com',    'Petropolis',      'RJ', '2026-04-03'),
    (23, 'Wesley Barbosa',    'wesley.barbosa@example.com',    'Rio de Janeiro', 'RJ', '2026-04-09'),
    (24, 'Yasmin Correia',    'yasmin.correia@example.com',    'Vitoria',        'ES', '2026-04-14'),
    (25, 'Alexandre Pires',   'alexandre.pires@example.com',   'Campinas',       'SP', '2026-04-21'),
    (26, 'Beatriz Farias',    'beatriz.farias@example.com',    'Niteroi',        'RJ', '2026-05-02'),
    (27, 'Caio Monteiro',     'caio.monteiro@example.com',     'Juiz de Fora',   'MG', '2026-05-08'),
    (28, 'Daniela Silveira',  'daniela.silveira@example.com',  'Curitiba',       'PR', '2026-05-16'),
    (29, 'Enzo Guimaraes',    'enzo.guimaraes@example.com',    'Nova Friburgo',  'RJ', '2026-06-01'),
    (30, 'Fernanda Campos',   'fernanda.campos@example.com',   'Sao Paulo',      'SP', '2026-06-07');

-- ---------------------------------------------------------------------------
-- PEDIDOS
-- 10 pedidos por mes entre janeiro e junho de 2026.
-- ---------------------------------------------------------------------------
INSERT INTO pedidos (
    id_pedido,
    id_cliente,
    data_pedido,
    status_pedido,
    canal_venda
) VALUES
    (1,  1,  '2026-01-03', 'concluido', 'site'),
    (2,  2,  '2026-01-05', 'concluido', 'aplicativo'),
    (3,  3,  '2026-01-08', 'concluido', 'marketplace'),
    (4,  4,  '2026-01-11', 'cancelado', 'site'),
    (5,  5,  '2026-01-14', 'concluido', 'aplicativo'),
    (6,  1,  '2026-01-17', 'concluido', 'site'),
    (7,  6,  '2026-01-20', 'concluido', 'marketplace'),
    (8,  7,  '2026-01-23', 'concluido', 'site'),
    (9,  8,  '2026-01-26', 'pendente',  'aplicativo'),
    (10, 2,  '2026-01-29', 'concluido', 'site'),

    (11, 3,  '2026-02-02', 'concluido', 'marketplace'),
    (12, 9,  '2026-02-05', 'concluido', 'site'),
    (13, 10, '2026-02-08', 'concluido', 'aplicativo'),
    (14, 5,  '2026-02-11', 'cancelado', 'marketplace'),
    (15, 11, '2026-02-14', 'concluido', 'site'),
    (16, 1,  '2026-02-17', 'concluido', 'aplicativo'),
    (17, 12, '2026-02-20', 'concluido', 'site'),
    (18, 6,  '2026-02-22', 'concluido', 'marketplace'),
    (19, 13, '2026-02-25', 'pendente',  'site'),
    (20, 7,  '2026-02-27', 'concluido', 'aplicativo'),

    (21, 14, '2026-03-02', 'concluido', 'site'),
    (22, 2,  '2026-03-05', 'concluido', 'marketplace'),
    (23, 15, '2026-03-08', 'concluido', 'aplicativo'),
    (24, 8,  '2026-03-11', 'cancelado', 'site'),
    (25, 16, '2026-03-14', 'concluido', 'site'),
    (26, 3,  '2026-03-17', 'concluido', 'marketplace'),
    (27, 17, '2026-03-20', 'concluido', 'aplicativo'),
    (28, 10, '2026-03-23', 'concluido', 'site'),
    (29, 18, '2026-03-26', 'pendente',  'marketplace'),
    (30, 1,  '2026-03-29', 'concluido', 'aplicativo'),

    (31, 19, '2026-04-02', 'concluido', 'site'),
    (32, 4,  '2026-04-05', 'concluido', 'aplicativo'),
    (33, 20, '2026-04-08', 'concluido', 'marketplace'),
    (34, 11, '2026-04-11', 'cancelado', 'site'),
    (35, 21, '2026-04-14', 'concluido', 'aplicativo'),
    (36, 5,  '2026-04-17', 'concluido', 'site'),
    (37, 22, '2026-04-20', 'concluido', 'marketplace'),
    (38, 12, '2026-04-23', 'concluido', 'site'),
    (39, 23, '2026-04-26', 'pendente',  'aplicativo'),
    (40, 2,  '2026-04-29', 'concluido', 'site'),

    (41, 24, '2026-05-02', 'concluido', 'marketplace'),
    (42, 6,  '2026-05-05', 'concluido', 'site'),
    (43, 25, '2026-05-08', 'concluido', 'aplicativo'),
    (44, 13, '2026-05-11', 'cancelado', 'marketplace'),
    (45, 26, '2026-05-14', 'concluido', 'site'),
    (46, 7,  '2026-05-17', 'concluido', 'aplicativo'),
    (47, 27, '2026-05-20', 'concluido', 'site'),
    (48, 14, '2026-05-23', 'concluido', 'marketplace'),
    (49, 28, '2026-05-26', 'pendente',  'site'),
    (50, 3,  '2026-05-29', 'concluido', 'aplicativo'),

    (51, 29, '2026-06-02', 'concluido', 'site'),
    (52, 8,  '2026-06-05', 'concluido', 'marketplace'),
    (53, 30, '2026-06-08', 'concluido', 'aplicativo'),
    (54, 15, '2026-06-11', 'cancelado', 'site'),
    (55, 16, '2026-06-14', 'concluido', 'site'),
    (56, 1,  '2026-06-17', 'concluido', 'aplicativo'),
    (57, 18, '2026-06-20', 'concluido', 'marketplace'),
    (58, 20, '2026-06-23', 'concluido', 'site'),
    (59, 22, '2026-06-26', 'pendente',  'aplicativo'),
    (60, 2,  '2026-06-29', 'concluido', 'site');

-- ---------------------------------------------------------------------------
-- ITENS DOS PEDIDOS
-- Cada pedido recebe dois produtos diferentes.
-- Os precos sao copiados do cadastro para preservar o valor da venda.
-- ---------------------------------------------------------------------------
INSERT INTO itens_pedido (
    id_pedido,
    id_produto,
    quantidade,
    preco_unitario,
    desconto_percentual
)
SELECT
    pe.id_pedido,
    pr.id_produto,
    1 + MOD(pe.id_pedido, 3) AS quantidade,
    pr.preco_venda,
    CASE
        WHEN MOD(pe.id_pedido, 4) = 0 THEN 5.00
        ELSE 0.00
    END AS desconto_percentual
FROM pedidos AS pe
INNER JOIN produtos AS pr
    ON pr.id_produto = MOD(pe.id_pedido * 3, 24) + 1;

INSERT INTO itens_pedido (
    id_pedido,
    id_produto,
    quantidade,
    preco_unitario,
    desconto_percentual
)
SELECT
    pe.id_pedido,
    pr.id_produto,
    1 + MOD(pe.id_pedido + 1, 2) AS quantidade,
    pr.preco_venda,
    CASE
        WHEN MOD(pe.id_pedido, 6) = 0 THEN 10.00
        ELSE 0.00
    END AS desconto_percentual
FROM pedidos AS pe
INNER JOIN produtos AS pr
    ON pr.id_produto = MOD(pe.id_pedido * 7 + 5, 24) + 1;

-- ---------------------------------------------------------------------------
-- PAGAMENTOS
-- O valor e calculado a partir dos itens para evitar divergencias.
-- ---------------------------------------------------------------------------
INSERT INTO pagamentos (
    id_pedido,
    forma_pagamento,
    valor_pago,
    status_pagamento,
    data_pagamento
)
SELECT
    pe.id_pedido,
    CASE MOD(pe.id_pedido, 4)
        WHEN 0 THEN 'pix'
        WHEN 1 THEN 'cartao_credito'
        WHEN 2 THEN 'cartao_debito'
        ELSE 'boleto'
    END AS forma_pagamento,
    ROUND(
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ),
        2
    ) AS valor_pago,
    CASE pe.status_pedido
        WHEN 'concluido' THEN 'aprovado'
        WHEN 'cancelado' THEN 'estornado'
        ELSE 'aguardando'
    END AS status_pagamento,
    CASE
        WHEN pe.status_pedido = 'pendente' THEN NULL
        ELSE pe.data_pedido
    END AS data_pagamento
FROM pedidos AS pe
INNER JOIN itens_pedido AS ip
    ON ip.id_pedido = pe.id_pedido
GROUP BY
    pe.id_pedido,
    pe.status_pedido,
    pe.data_pedido;

COMMIT;

SELECT
    (SELECT COUNT(*) FROM clientes) AS clientes,
    (SELECT COUNT(*) FROM categorias) AS categorias,
    (SELECT COUNT(*) FROM produtos) AS produtos,
    (SELECT COUNT(*) FROM pedidos) AS pedidos,
    (SELECT COUNT(*) FROM itens_pedido) AS itens,
    (SELECT COUNT(*) FROM pagamentos) AS pagamentos;
