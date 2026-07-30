-- ============================================================================
-- PROJETO SQL: ANALISE DE VENDAS E INDICADORES FINANCEIROS
-- Arquivo: 07_validacoes.sql
-- Objetivo: verificar quantidade, integridade e coerencia dos dados.
-- ============================================================================

USE portfolio_vendas;

-- 1. Quantidade esperada em cada tabela
SELECT 'clientes' AS tabela, COUNT(*) AS quantidade, 30 AS esperado
FROM clientes
UNION ALL
SELECT 'categorias', COUNT(*), 6
FROM categorias
UNION ALL
SELECT 'produtos', COUNT(*), 24
FROM produtos
UNION ALL
SELECT 'pedidos', COUNT(*), 60
FROM pedidos
UNION ALL
SELECT 'itens_pedido', COUNT(*), 120
FROM itens_pedido
UNION ALL
SELECT 'pagamentos', COUNT(*), 60
FROM pagamentos;

-- 2. Pedidos sem itens: resultado esperado = nenhuma linha
SELECT
    pe.id_pedido
FROM pedidos AS pe
LEFT JOIN itens_pedido AS ip
    ON ip.id_pedido = pe.id_pedido
WHERE ip.id_item IS NULL;

-- 3. Pedidos sem pagamento: resultado esperado = nenhuma linha
SELECT
    pe.id_pedido
FROM pedidos AS pe
LEFT JOIN pagamentos AS pg
    ON pg.id_pedido = pe.id_pedido
WHERE pg.id_pagamento IS NULL;

-- 4. Diferenca entre itens e pagamento: resultado esperado = nenhuma linha
SELECT
    ip.id_pedido,
    ROUND(
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ),
        2
    ) AS total_itens,
    pg.valor_pago,
    ROUND(
        SUM(
            ip.quantidade
            * ip.preco_unitario
            * (1 - ip.desconto_percentual / 100)
        ) - pg.valor_pago,
        2
    ) AS diferenca
FROM itens_pedido AS ip
INNER JOIN pagamentos AS pg
    ON pg.id_pedido = ip.id_pedido
GROUP BY
    ip.id_pedido,
    pg.valor_pago
HAVING ABS(diferenca) > 0.01;

-- 5. Status de pedido e pagamento incompativeis: nenhuma linha esperada
SELECT
    pe.id_pedido,
    pe.status_pedido,
    pg.status_pagamento
FROM pedidos AS pe
INNER JOIN pagamentos AS pg
    ON pg.id_pedido = pe.id_pedido
WHERE (
        pe.status_pedido = 'concluido'
        AND pg.status_pagamento <> 'aprovado'
    )
   OR (
        pe.status_pedido = 'cancelado'
        AND pg.status_pagamento <> 'estornado'
    )
   OR (
        pe.status_pedido = 'pendente'
        AND pg.status_pagamento <> 'aguardando'
    );

-- 6. Resumo final dos status
SELECT
    pe.status_pedido,
    pg.status_pagamento,
    COUNT(*) AS quantidade
FROM pedidos AS pe
INNER JOIN pagamentos AS pg
    ON pg.id_pedido = pe.id_pedido
GROUP BY
    pe.status_pedido,
    pg.status_pagamento
ORDER BY pe.status_pedido;

-- Resultado esperado:
-- cancelado | estornado  | 6
-- concluido | aprovado   | 48
-- pendente  | aguardando | 6
