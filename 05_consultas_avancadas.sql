-- ============================================================================
-- PROJETO SQL: ANALISE DE VENDAS E INDICADORES FINANCEIROS
-- Arquivo: 05_consultas_avancadas.sql
-- Objetivo: demonstrar CTEs e funcoes de janela do MySQL 8.0.
-- ============================================================================

USE portfolio_vendas;

-- 1. CRESCIMENTO DO FATURAMENTO EM RELACAO AO MES ANTERIOR
WITH faturamento_mensal AS (
    SELECT
        DATE_FORMAT(pe.data_pedido, '%Y-%m') AS mes,
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ) AS faturamento
    FROM pedidos AS pe
    INNER JOIN itens_pedido AS ip
        ON ip.id_pedido = pe.id_pedido
    WHERE pe.status_pedido = 'concluido'
    GROUP BY DATE_FORMAT(pe.data_pedido, '%Y-%m')
),
comparacao AS (
    SELECT
        mes,
        faturamento,
        LAG(faturamento) OVER (ORDER BY mes) AS faturamento_anterior
    FROM faturamento_mensal
)
SELECT
    mes,
    ROUND(faturamento, 2) AS faturamento,
    ROUND(faturamento_anterior, 2) AS faturamento_anterior,
    ROUND(faturamento - faturamento_anterior, 2) AS variacao_valor,
    ROUND(
        100
        * (faturamento - faturamento_anterior)
        / NULLIF(faturamento_anterior, 0),
        2
    ) AS crescimento_percentual
FROM comparacao
ORDER BY mes;

-- 2. RANKING DOS PRODUTOS DENTRO DE CADA CATEGORIA
WITH vendas_produto AS (
    SELECT
        ca.nome AS categoria,
        pr.id_produto,
        pr.nome AS produto,
        SUM(ip.quantidade) AS unidades_vendidas,
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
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
        ca.nome,
        pr.id_produto,
        pr.nome
),
ranking AS (
    SELECT
        categoria,
        produto,
        unidades_vendidas,
        receita,
        RANK() OVER (
            PARTITION BY categoria
            ORDER BY receita DESC
        ) AS posicao
    FROM vendas_produto
)
SELECT
    categoria,
    posicao,
    produto,
    unidades_vendidas,
    ROUND(receita, 2) AS receita
FROM ranking
ORDER BY categoria, posicao, produto;

-- 3. PRODUTO MAIS VENDIDO EM CADA MES
WITH vendas_mes_produto AS (
    SELECT
        DATE_FORMAT(pe.data_pedido, '%Y-%m') AS mes,
        pr.id_produto,
        pr.nome AS produto,
        SUM(ip.quantidade) AS unidades_vendidas
    FROM pedidos AS pe
    INNER JOIN itens_pedido AS ip
        ON ip.id_pedido = pe.id_pedido
    INNER JOIN produtos AS pr
        ON pr.id_produto = ip.id_produto
    WHERE pe.status_pedido = 'concluido'
    GROUP BY
        DATE_FORMAT(pe.data_pedido, '%Y-%m'),
        pr.id_produto,
        pr.nome
),
ranking_mensal AS (
    SELECT
        mes,
        produto,
        unidades_vendidas,
        ROW_NUMBER() OVER (
            PARTITION BY mes
            ORDER BY unidades_vendidas DESC, produto
        ) AS posicao
    FROM vendas_mes_produto
)
SELECT
    mes,
    produto,
    unidades_vendidas
FROM ranking_mensal
WHERE posicao = 1
ORDER BY mes;

-- 4. SEGMENTACAO DE CLIENTES POR QUANTIDADE E VALOR COMPRADO
WITH metricas_cliente AS (
    SELECT
        cl.id_cliente,
        cl.nome AS cliente,
        COUNT(DISTINCT pe.id_pedido) AS total_pedidos,
        COALESCE(
            SUM(
                ip.quantidade
                * ip.preco_unitario
                * (1 - ip.desconto_percentual / 100)
            ),
            0
        ) AS valor_total
    FROM clientes AS cl
    LEFT JOIN pedidos AS pe
        ON pe.id_cliente = cl.id_cliente
       AND pe.status_pedido = 'concluido'
    LEFT JOIN itens_pedido AS ip
        ON ip.id_pedido = pe.id_pedido
    GROUP BY
        cl.id_cliente,
        cl.nome
)
SELECT
    id_cliente,
    cliente,
    total_pedidos,
    ROUND(valor_total, 2) AS valor_total,
    CASE
        WHEN total_pedidos >= 3 AND valor_total >= 1500 THEN 'VIP'
        WHEN total_pedidos >= 2 THEN 'recorrente'
        WHEN total_pedidos = 1 THEN 'novo'
        ELSE 'sem_compra_concluida'
    END AS segmento
FROM metricas_cliente
ORDER BY valor_total DESC, cliente;

-- 5. ANALISE RFM SIMPLIFICADA
-- Recencia: dias desde a ultima compra ate 01/07/2026.
-- Frequencia: quantidade de pedidos concluidos.
-- Monetario: valor total comprado.
WITH rfm AS (
    SELECT
        cl.id_cliente,
        cl.nome AS cliente,
        DATEDIFF(
            '2026-07-01',
            MAX(pe.data_pedido)
        ) AS recencia_dias,
        COUNT(DISTINCT pe.id_pedido) AS frequencia,
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ) AS monetario
    FROM clientes AS cl
    INNER JOIN pedidos AS pe
        ON pe.id_cliente = cl.id_cliente
    INNER JOIN itens_pedido AS ip
        ON ip.id_pedido = pe.id_pedido
    WHERE pe.status_pedido = 'concluido'
    GROUP BY
        cl.id_cliente,
        cl.nome
)
SELECT
    id_cliente,
    cliente,
    recencia_dias,
    frequencia,
    ROUND(monetario, 2) AS monetario,
    CASE
        WHEN recencia_dias <= 30 AND frequencia >= 2 THEN 'campeao'
        WHEN recencia_dias <= 60 THEN 'recente'
        WHEN frequencia >= 2 THEN 'fiel'
        ELSE 'em_risco'
    END AS perfil_rfm
FROM rfm
ORDER BY monetario DESC;

-- 6. RECEITA ACUMULADA E PARTICIPACAO ACUMULADA DOS PRODUTOS
WITH receita_produto AS (
    SELECT
        pr.id_produto,
        pr.nome AS produto,
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ) AS receita
    FROM pedidos AS pe
    INNER JOIN itens_pedido AS ip
        ON ip.id_pedido = pe.id_pedido
    INNER JOIN produtos AS pr
        ON pr.id_produto = ip.id_produto
    WHERE pe.status_pedido = 'concluido'
    GROUP BY
        pr.id_produto,
        pr.nome
)
SELECT
    produto,
    ROUND(receita, 2) AS receita,
    ROUND(
        SUM(receita) OVER (
            ORDER BY receita DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS receita_acumulada,
    ROUND(
        100
        * SUM(receita) OVER (
            ORDER BY receita DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        )
        / SUM(receita) OVER (),
        2
    ) AS participacao_acumulada_percentual
FROM receita_produto
ORDER BY receita DESC;

-- 7. MEDIA MOVEL DE TRES MESES DO FATURAMENTO
WITH faturamento_mensal AS (
    SELECT
        DATE_FORMAT(pe.data_pedido, '%Y-%m') AS mes,
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ) AS faturamento
    FROM pedidos AS pe
    INNER JOIN itens_pedido AS ip
        ON ip.id_pedido = pe.id_pedido
    WHERE pe.status_pedido = 'concluido'
    GROUP BY DATE_FORMAT(pe.data_pedido, '%Y-%m')
)
SELECT
    mes,
    ROUND(faturamento, 2) AS faturamento,
    ROUND(
        AVG(faturamento) OVER (
            ORDER BY mes
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS media_movel_tres_meses
FROM faturamento_mensal
ORDER BY mes;

-- 8. PRIMEIRA E ULTIMA COMPRA DE CADA CLIENTE
SELECT
    cl.id_cliente,
    cl.nome AS cliente,
    MIN(pe.data_pedido) AS primeira_compra,
    MAX(pe.data_pedido) AS ultima_compra,
    COUNT(DISTINCT pe.id_pedido) AS pedidos_concluidos,
    DATEDIFF(
        MAX(pe.data_pedido),
        MIN(pe.data_pedido)
    ) AS dias_entre_primeira_e_ultima
FROM clientes AS cl
INNER JOIN pedidos AS pe
    ON pe.id_cliente = cl.id_cliente
WHERE pe.status_pedido = 'concluido'
GROUP BY
    cl.id_cliente,
    cl.nome
ORDER BY pedidos_concluidos DESC, ultima_compra DESC;
