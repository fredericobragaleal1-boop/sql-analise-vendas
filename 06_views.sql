-- ============================================================================
-- PROJETO SQL: ANALISE DE VENDAS E INDICADORES FINANCEIROS
-- Arquivo: 06_views.sql
-- Objetivo: criar camadas reutilizaveis para analise.
-- ============================================================================

USE portfolio_vendas;

-- ---------------------------------------------------------------------------
-- VIEW 1: uma linha por item vendido
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_detalhes_vendas AS
SELECT
    pe.id_pedido,
    pe.data_pedido,
    pe.status_pedido,
    pe.canal_venda,
    cl.id_cliente,
    cl.nome AS cliente,
    cl.cidade,
    cl.estado,
    pr.id_produto,
    pr.sku,
    pr.nome AS produto,
    ca.nome AS categoria,
    ip.quantidade,
    ip.preco_unitario,
    ip.desconto_percentual,
    ROUND(
        ip.quantidade
        * ip.preco_unitario
        * (1 - ip.desconto_percentual / 100),
        2
    ) AS receita_liquida,
    ROUND(
        ip.quantidade * pr.custo_unitario,
        2
    ) AS custo_total,
    ROUND(
        ip.quantidade
        * (
            ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
            - pr.custo_unitario
        ),
        2
    ) AS lucro_bruto
FROM pedidos AS pe
INNER JOIN clientes AS cl
    ON cl.id_cliente = pe.id_cliente
INNER JOIN itens_pedido AS ip
    ON ip.id_pedido = pe.id_pedido
INNER JOIN produtos AS pr
    ON pr.id_produto = ip.id_produto
INNER JOIN categorias AS ca
    ON ca.id_categoria = pr.id_categoria;

-- ---------------------------------------------------------------------------
-- VIEW 2: uma linha por pedido
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_resumo_pedidos AS
SELECT
    pe.id_pedido,
    pe.data_pedido,
    pe.status_pedido,
    pe.canal_venda,
    cl.id_cliente,
    cl.nome AS cliente,
    cl.estado,
    COUNT(ip.id_item) AS tipos_de_item,
    SUM(ip.quantidade) AS unidades,
    ROUND(
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ),
        2
    ) AS valor_pedido,
    pg.forma_pagamento,
    pg.status_pagamento
FROM pedidos AS pe
INNER JOIN clientes AS cl
    ON cl.id_cliente = pe.id_cliente
INNER JOIN itens_pedido AS ip
    ON ip.id_pedido = pe.id_pedido
INNER JOIN pagamentos AS pg
    ON pg.id_pedido = pe.id_pedido
GROUP BY
    pe.id_pedido,
    pe.data_pedido,
    pe.status_pedido,
    pe.canal_venda,
    cl.id_cliente,
    cl.nome,
    cl.estado,
    pg.forma_pagamento,
    pg.status_pagamento;

-- ---------------------------------------------------------------------------
-- VIEW 3: indicadores mensais dos pedidos concluidos
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_kpis_mensais AS
SELECT
    DATE_FORMAT(data_pedido, '%Y-%m') AS mes,
    COUNT(DISTINCT id_pedido) AS pedidos_concluidos,
    ROUND(SUM(receita_liquida), 2) AS faturamento,
    ROUND(
        SUM(receita_liquida) / COUNT(DISTINCT id_pedido),
        2
    ) AS ticket_medio,
    ROUND(SUM(lucro_bruto), 2) AS lucro_bruto,
    ROUND(
        100 * SUM(lucro_bruto) / NULLIF(SUM(receita_liquida), 0),
        2
    ) AS margem_percentual
FROM vw_detalhes_vendas
WHERE status_pedido = 'concluido'
GROUP BY DATE_FORMAT(data_pedido, '%Y-%m');

-- Exemplos de uso
SELECT *
FROM vw_detalhes_vendas
WHERE status_pedido = 'concluido'
ORDER BY data_pedido, id_pedido;

SELECT *
FROM vw_resumo_pedidos
ORDER BY data_pedido, id_pedido;

SELECT *
FROM vw_kpis_mensais
ORDER BY mes;
