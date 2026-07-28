-- =====================================================
-- Projeto: Análise de Dados - Olist
-- Arquivo: perguntas_negocio.sql
-- Descrição: Consultas SQL desenvolvidas para responder
-- às perguntas de negócio utilizadas no dashboard.
-- =====================================================


-- =====================================================
-- Pergunta de Negócio 1
-- Qual é o total de pedidos realizados?
-- =====================================================

SELECT
    COUNT(*) AS total_de_pedidos
FROM public.orders;


-- =====================================================
-- Pergunta de Negócio 2
-- Qual é o faturamento total dos pedidos entregues?
-- =====================================================

SELECT
    ROUND(SUM(pay.payment_value), 2) AS faturamento_total
FROM public.orders AS ord
INNER JOIN public.order_payments AS pay
    ON ord.order_id = pay.order_id
WHERE ord.order_status = 'delivered';


-- =====================================================
-- Pergunta de Negócio 3
-- Qual é o ticket médio dos pedidos entregues?
-- =====================================================

SELECT
    ROUND(SUM(pay.payment_value) / COUNT(*), 2) AS ticket_medio
FROM public.orders AS ord
INNER JOIN public.order_payments AS pay
    ON ord.order_id = pay.order_id
WHERE ord.order_status = 'delivered';


-- =====================================================
-- Pergunta de Negócio 4
-- Como o faturamento evoluiu ao longo dos meses?
-- =====================================================

SELECT
    date_trunc('month', order_purchase_timestamp)::date AS data,
    SUM(payment_value) AS faturamento_total
FROM public.orders AS ord
INNER JOIN public.order_payments AS pay
    ON ord.order_id = pay.order_id
WHERE ord.order_status = 'delivered'
GROUP BY date_trunc('month', order_purchase_timestamp)
ORDER BY date_trunc('month', order_purchase_timestamp);


-- =====================================================
-- Pergunta de Negócio 5
-- Como a quantidade de pedidos evoluiu ao longo dos meses?
-- =====================================================

SELECT
    date_trunc('month', order_purchase_timestamp)::date AS data,
    COUNT(*) AS total_de_pedidos
FROM public.orders
GROUP BY date_trunc('month', order_purchase_timestamp)
ORDER BY date_trunc('month', order_purchase_timestamp);


-- =====================================================
-- Pergunta de Negócio 6
-- Quais são as 10 categorias de produtos mais vendidas?
-- =====================================================

SELECT
    pro.product_category_name AS categoria,
    COUNT(*) AS vendas
FROM public.order_items AS item
INNER JOIN public.products AS pro
    ON item.product_id = pro.product_id
INNER JOIN public.orders AS ord
    ON item.order_id = ord.order_id
WHERE pro.product_category_name IS NOT NULL
  AND ord.order_status = 'delivered'
GROUP BY product_category_name
ORDER BY vendas DESC
LIMIT 10;


-- =====================================================
-- Pergunta de Negócio 7
-- Quais estados concentram o maior faturamento?
-- =====================================================

SELECT
    cus.customer_state AS estado,
    ROUND(SUM(payment_value), 2) AS faturamento
FROM public.orders AS ord
INNER JOIN public.customers AS cus
    ON ord.customer_id = cus.customer_id
INNER JOIN public.order_payments AS pay
    ON ord.order_id = pay.order_id
WHERE ord.order_status = 'delivered'
GROUP BY customer_state
ORDER BY faturamento DESC;


-- =====================================================
-- Pergunta de Negócio 8
-- Quais estados possuem a maior quantidade de pedidos?
-- =====================================================

SELECT
    cus.customer_state AS estado,
    COUNT(ord.order_id) AS pedidos
FROM public.orders AS ord
INNER JOIN public.customers AS cus
    ON ord.customer_id = cus.customer_id
GROUP BY cus.customer_state
ORDER BY pedidos DESC;


-- =====================================================
-- Pergunta de Negócio 9
-- Quais são as formas de pagamento mais utilizadas?
-- =====================================================

SELECT
    payment_type AS meio_de_pagamento,
    COUNT(payment_type) AS total
FROM public.order_payments
WHERE payment_type NOT IN ('not_defined')
GROUP BY payment_type
ORDER BY total DESC;


-- =====================================================
-- Pergunta de Negócio 10
-- Qual é o valor médio por forma de pagamento?
-- =====================================================

SELECT
    payment_type AS tipo_de_pagamento,
    ROUND(AVG(payment_value), 2) AS valor_medio
FROM public.order_payments
WHERE payment_type <> 'not_defined'
GROUP BY payment_type
ORDER BY valor_medio DESC;


-- =====================================================
-- Pergunta de Negócio 11
-- Qual é o tempo médio de entrega dos pedidos?
-- =====================================================

SELECT
    ROUND(
        AVG(order_delivered_customer_date::date - order_purchase_timestamp::date)
    ) AS tempo_medio_de_entrega
FROM public.orders
WHERE order_status = 'delivered';


-- =====================================================
-- Pergunta de Negócio 12
-- Qual é a proporção de pedidos entregues no prazo e atrasados?
-- =====================================================

WITH status_entrega AS (
    SELECT
        CASE
            WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 'Atrasado'
            ELSE 'No_Prazo'
        END AS status
    FROM public.orders
    WHERE order_status = 'delivered'
)

SELECT
    status,
    COUNT(*) AS total
FROM status_entrega
GROUP BY status;