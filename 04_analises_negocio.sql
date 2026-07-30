-- ============================================================================
-- PROJETO SQL: ANALISE DE VENDAS E INDICADORES FINANCEIROS
-- Arquivo: 04_analises_negocio.sql
-- Objetivo: responder perguntas reais de uma area comercial e financeira.
-- ============================================================================

USE portfolio_vendas;

-- 1. KPI GERAL: pedidos, faturamento, ticket medio e lucro bruto
SELECT
    COUNT(DISTINCT pe.id_pedido) AS pedidos_concluidos,
    ROUND(
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ),
        2
    ) AS faturamento_liquido,
    ROUND(
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ) / COUNT(DISTINCT pe.id_pedido),
        2
    ) AS ticket_medio,
    ROUND(
        SUM(
            ip.quantidade
            * (
                ip.preco_unitario
                * (1 - ip.desconto_percentual / 100)
                - pr.custo_unitario
            )
        ),
        2
    ) AS lucro_bruto_estimado
FROM pedidos AS pe
INNER JOIN itens_pedido AS ip
    ON ip.id_pedido = pe.id_pedido
INNER JOIN produtos AS pr
    ON pr.id_produto = ip.id_produto
WHERE pe.status_pedido = 'concluido';

-- 2. FATURAMENTO E LUCRO POR MES
SELECT
    DATE_FORMAT(pe.data_pedido, '%Y-%m') AS mes,
    COUNT(DISTINCT pe.id_pedido) AS pedidos,
    ROUND(
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ),
        2
    ) AS faturamento,
    ROUND(
        SUM(
            ip.quantidade
            * (
                ip.preco_unitario
                * (1 - ip.desconto_percentual / 100)
                - pr.custo_unitario
            )
        ),
        2
    ) AS lucro_bruto
FROM pedidos AS pe
INNER JOIN itens_pedido AS ip
    ON ip.id_pedido = pe.id_pedido
INNER JOIN produtos AS pr
    ON pr.id_produto = ip.id_produto
WHERE pe.status_pedido = 'concluido'
GROUP BY DATE_FORMAT(pe.data_pedido, '%Y-%m')
ORDER BY mes;

-- 3. RECEITA, CUSTO E MARGEM POR CATEGORIA
SELECT
    ca.nome AS categoria,
    ROUND(
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ),
        2
    ) AS receita,
    ROUND(
        SUM(ip.quantidade * pr.custo_unitario),
        2
    ) AS custo,
    ROUND(
        SUM(
            ip.quantidade
            * (
                ip.preco_unitario
                * (1 - ip.desconto_percentual / 100)
                - pr.custo_unitario
            )
        ),
        2
    ) AS lucro_bruto,
    ROUND(
        100
        * SUM(
            ip.quantidade
            * (
                ip.preco_unitario
                * (1 - ip.desconto_percentual / 100)
                - pr.custo_unitario
            )
        )
        / NULLIF(
            SUM(
                ip.quantidade
                * ip.preco_unitario
                * (1 - ip.desconto_percentual / 100)
            ),
            0
        ),
        2
    ) AS margem_percentual
FROM pedidos AS pe
INNER JOIN itens_pedido AS ip
    ON ip.id_pedido = pe.id_pedido
INNER JOIN produtos AS pr
    ON pr.id_produto = ip.id_produto
INNER JOIN categorias AS ca
    ON ca.id_categoria = pr.id_categoria
WHERE pe.status_pedido = 'concluido'
GROUP BY
    ca.id_categoria,
    ca.nome
ORDER BY lucro_bruto DESC;

-- 4. DEZ PRODUTOS COM MAIOR RECEITA
SELECT
    pr.sku,
    pr.nome AS produto,
    ca.nome AS categoria,
    SUM(ip.quantidade) AS unidades_vendidas,
    ROUND(
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ),
        2
    ) AS receita
FROM pedidos AS pe
INNER JOIN itens_pedido AS ip
    ON ip.id_pedido = pe.id_pedido
INNER JOIN produtos AS pr
    ON pr.id_produto = ip.id_produto
INNER JOIN categorias AS ca
    ON ca.id_categoria = pr.id_categoria
WHERE pe.status_pedido = 'concluido'
GROUP BY
    pr.id_produto,
    pr.sku,
    pr.nome,
    ca.nome
ORDER BY receita DESC
LIMIT 10;

-- 5. DEZ CLIENTES COM MAIOR VALOR COMPRADO
SELECT
    cl.id_cliente,
    cl.nome AS cliente,
    cl.cidade,
    cl.estado,
    COUNT(DISTINCT pe.id_pedido) AS total_pedidos,
    ROUND(
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ),
        2
    ) AS valor_total
FROM clientes AS cl
INNER JOIN pedidos AS pe
    ON pe.id_cliente = cl.id_cliente
INNER JOIN itens_pedido AS ip
    ON ip.id_pedido = pe.id_pedido
WHERE pe.status_pedido = 'concluido'
GROUP BY
    cl.id_cliente,
    cl.nome,
    cl.cidade,
    cl.estado
ORDER BY valor_total DESC
LIMIT 10;

-- 6. FATURAMENTO E TICKET MEDIO POR CANAL
WITH totais_pedido AS (
    SELECT
        pe.id_pedido,
        pe.canal_venda,
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ) AS total_pedido
    FROM pedidos AS pe
    INNER JOIN itens_pedido AS ip
        ON ip.id_pedido = pe.id_pedido
    WHERE pe.status_pedido = 'concluido'
    GROUP BY
        pe.id_pedido,
        pe.canal_venda
)
SELECT
    canal_venda,
    COUNT(*) AS pedidos,
    ROUND(SUM(total_pedido), 2) AS faturamento,
    ROUND(AVG(total_pedido), 2) AS ticket_medio
FROM totais_pedido
GROUP BY canal_venda
ORDER BY faturamento DESC;

-- 7. TAXA DE CANCELAMENTO GERAL
SELECT
    COUNT(*) AS total_pedidos,
    SUM(status_pedido = 'cancelado') AS pedidos_cancelados,
    ROUND(
        100 * SUM(status_pedido = 'cancelado') / COUNT(*),
        2
    ) AS taxa_cancelamento_percentual
FROM pedidos;

-- 8. TAXA DE CANCELAMENTO POR CANAL
SELECT
    canal_venda,
    COUNT(*) AS total_pedidos,
    SUM(status_pedido = 'cancelado') AS cancelados,
    ROUND(
        100 * SUM(status_pedido = 'cancelado') / COUNT(*),
        2
    ) AS taxa_cancelamento_percentual
FROM pedidos
GROUP BY canal_venda
ORDER BY taxa_cancelamento_percentual DESC;

-- 9. PARTICIPACAO DE CADA ESTADO NO FATURAMENTO
WITH faturamento_estado AS (
    SELECT
        cl.estado,
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ) AS faturamento
    FROM clientes AS cl
    INNER JOIN pedidos AS pe
        ON pe.id_cliente = cl.id_cliente
    INNER JOIN itens_pedido AS ip
        ON ip.id_pedido = pe.id_pedido
    WHERE pe.status_pedido = 'concluido'
    GROUP BY cl.estado
)
SELECT
    estado,
    ROUND(faturamento, 2) AS faturamento,
    ROUND(
        100 * faturamento / SUM(faturamento) OVER (),
        2
    ) AS participacao_percentual
FROM faturamento_estado
ORDER BY faturamento DESC;

-- 10. CLIENTES RECORRENTES: mais de um pedido concluido
SELECT
    cl.id_cliente,
    cl.nome AS cliente,
    COUNT(DISTINCT pe.id_pedido) AS pedidos_concluidos
FROM clientes AS cl
INNER JOIN pedidos AS pe
    ON pe.id_cliente = cl.id_cliente
WHERE pe.status_pedido = 'concluido'
GROUP BY
    cl.id_cliente,
    cl.nome
HAVING COUNT(DISTINCT pe.id_pedido) > 1
ORDER BY pedidos_concluidos DESC, cliente;

-- 11. PRODUTOS COM ESTOQUE BAIXO E VALOR POTENCIAL EM ESTOQUE
SELECT
    pr.sku,
    pr.nome AS produto,
    ca.nome AS categoria,
    pr.estoque_atual,
    pr.custo_unitario,
    ROUND(pr.estoque_atual * pr.custo_unitario, 2) AS capital_em_estoque
FROM produtos AS pr
INNER JOIN categorias AS ca
    ON ca.id_categoria = pr.id_categoria
WHERE pr.estoque_atual < 10
ORDER BY pr.estoque_atual, produto;

-- 12. CONCILIACAO: valor calculado dos itens versus valor do pagamento
SELECT
    pe.id_pedido,
    pe.status_pedido,
    ROUND(
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ),
        2
    ) AS total_calculado,
    pg.valor_pago,
    ROUND(
        pg.valor_pago
        - SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ),
        2
    ) AS diferenca
FROM pedidos AS pe
INNER JOIN itens_pedido AS ip
    ON ip.id_pedido = pe.id_pedido
INNER JOIN pagamentos AS pg
    ON pg.id_pedido = pe.id_pedido
GROUP BY
    pe.id_pedido,
    pe.status_pedido,
    pg.valor_pago
HAVING ABS(diferenca) > 0.01
ORDER BY ABS(diferenca) DESC;

-- Se os dados estiverem integros, a consulta 12 nao deve retornar linhas.
