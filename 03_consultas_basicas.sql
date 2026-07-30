-- ============================================================================
-- PROJETO SQL: ANALISE DE VENDAS E INDICADORES FINANCEIROS
-- Arquivo: 03_consultas_basicas.sql
-- Objetivo: praticar selecao, filtros, ordenacao e agregacoes.
-- ============================================================================

USE portfolio_vendas;

-- 1. Listar todos os clientes em ordem alfabetica
SELECT
    id_cliente,
    nome,
    cidade,
    estado,
    data_cadastro
FROM clientes
ORDER BY nome;

-- 2. Listar os produtos ativos do maior para o menor preco
SELECT
    sku,
    nome,
    preco_venda,
    estoque_atual
FROM produtos
WHERE ativo = TRUE
ORDER BY preco_venda DESC;

-- 3. Encontrar produtos com estoque abaixo de 10 unidades
SELECT
    sku,
    nome,
    estoque_atual
FROM produtos
WHERE estoque_atual < 10
ORDER BY estoque_atual;

-- 4. Contar clientes por estado
SELECT
    estado,
    COUNT(*) AS total_clientes
FROM clientes
GROUP BY estado
ORDER BY total_clientes DESC, estado;

-- 5. Contar pedidos por status
SELECT
    status_pedido,
    COUNT(*) AS total_pedidos
FROM pedidos
GROUP BY status_pedido
ORDER BY total_pedidos DESC;

-- 6. Exibir pedidos realizados em marco de 2026
SELECT
    id_pedido,
    id_cliente,
    data_pedido,
    status_pedido,
    canal_venda
FROM pedidos
WHERE data_pedido >= '2026-03-01'
  AND data_pedido < '2026-04-01'
ORDER BY data_pedido;

-- 7. Calcular preco medio, menor preco e maior preco dos produtos
SELECT
    ROUND(AVG(preco_venda), 2) AS preco_medio,
    MIN(preco_venda) AS menor_preco,
    MAX(preco_venda) AS maior_preco
FROM produtos
WHERE ativo = TRUE;

-- 8. Calcular o valor bruto de cada item vendido
SELECT
    id_pedido,
    id_produto,
    quantidade,
    preco_unitario,
    ROUND(quantidade * preco_unitario, 2) AS valor_bruto
FROM itens_pedido
ORDER BY id_pedido, id_produto;

-- 9. Calcular o valor liquido de cada item depois do desconto
SELECT
    id_pedido,
    id_produto,
    quantidade,
    preco_unitario,
    desconto_percentual,
    ROUND(
        quantidade
        * preco_unitario
        * (1 - desconto_percentual / 100),
        2
    ) AS valor_liquido
FROM itens_pedido
ORDER BY id_pedido, id_produto;

-- 10. Listar formas de pagamento e quantidade de utilizacoes
SELECT
    forma_pagamento,
    COUNT(*) AS quantidade
FROM pagamentos
GROUP BY forma_pagamento
ORDER BY quantidade DESC, forma_pagamento;

-- 11. Encontrar categorias com pelo menos quatro produtos
SELECT
    c.nome AS categoria,
    COUNT(p.id_produto) AS total_produtos
FROM categorias AS c
LEFT JOIN produtos AS p
    ON p.id_categoria = c.id_categoria
GROUP BY
    c.id_categoria,
    c.nome
HAVING COUNT(p.id_produto) >= 4
ORDER BY total_produtos DESC, categoria;

-- 12. Exibir os dez pagamentos de maior valor
SELECT
    id_pedido,
    forma_pagamento,
    valor_pago,
    status_pagamento
FROM pagamentos
ORDER BY valor_pago DESC
LIMIT 10;
