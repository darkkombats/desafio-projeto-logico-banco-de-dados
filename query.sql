USE ecommerce;

-- ===============================================
-- Quantos pedidos foram feitos por cada cliente
-- ===============================================
SELECT 
    c.idClient,
    CONCAT(c.Fname, ' ', c.Lname) AS Cliente,
    COUNT(o.idOrder) AS TotalPedidos
FROM clients c
LEFT JOIN orders o ON c.idClient = o.idOrderClient
GROUP BY c.idClient, Cliente
ORDER BY TotalPedidos DESC;

-- ===============================================
-- Valor total de cada pedido (atributo derivado)
-- ===============================================
SELECT 
    o.idOrder,
    CONCAT(c.Fname, ' ', c.Lname) AS Cliente,
    SUM(po.PoQuantity * po.UnitPrice) AS ValorTotal
FROM orders o
JOIN clients c ON o.idOrderClient = c.idClient
JOIN productOrder po ON o.idOrder = po.idPOorder
GROUP BY o.idOrder, Cliente
ORDER BY ValorTotal DESC;

-- ===============================================
-- Clientes que fizeram mais de 1 pedido (HAVING)
-- ===============================================
SELECT 
    c.idClient,
    CONCAT(c.Fname, ' ', c.Lname) AS Cliente,
    COUNT(o.idOrder) AS QtdePedidos
FROM clients c
JOIN orders o ON c.idClient = o.idOrderClient
GROUP BY c.idClient, Cliente
HAVING COUNT(o.idOrder) > 1
ORDER BY QtdePedidos DESC;

-- ===============================================
-- Algum vendedor também é fornecedor? (JOIN com CNPJ/CPF)
-- ===============================================
SELECT 
    s.idSeller,
    s.SocialName AS NomeVendedor,
    f.idSupplier,
    f.SocialName AS NomeFornecedor,
    s.CNPJ,
    s.CPF
FROM seller s
JOIN supplier f 
    ON (s.CNPJ IS NOT NULL AND s.CNPJ = f.CNPJ)
    OR (s.CPF IS NOT NULL AND s.CPF = f.Contact);

-- ===============================================
-- Relação de produtos, fornecedores e quantidades
-- ===============================================
SELECT 
    p.idProduct,
    p.Pname AS Produto,
    f.SocialName AS Fornecedor,
    ps.Quantity AS QtdFornecida,
    ps.SupplierPrice AS PrecoFornecedor
FROM product p
JOIN ProductSupplier ps ON p.idProduct = ps.idPsProduct
JOIN supplier f ON ps.idPsSupplier = f.idSupplier
ORDER BY f.SocialName, p.Pname;

-- ===============================================
-- Produtos com estoque abaixo de 100 unidades
-- ===============================================
SELECT 
    p.idProduct,
    p.Pname,
    SUM(ps.Quantity) AS EstoqueTotal
FROM product p
LEFT JOIN ProductSupplier ps ON p.idProduct = ps.idPsProduct
GROUP BY p.idProduct, p.Pname
HAVING SUM(ps.Quantity) < 100
ORDER BY EstoqueTotal ASC;

-- ===============================================
-- Entregas em andamento com código de rastreio
-- ===============================================
SELECT 
    d.idDelivery,
    o.idOrder,
    CONCAT(c.Fname, ' ', c.Lname) AS Cliente,
    d.StatusEntrega,
    d.CodigoRastreio,
    d.Transportadora
FROM delivery d
JOIN orders o ON d.idOrder = o.idOrder
JOIN clients c ON o.idOrderClient = c.idClient
WHERE d.StatusEntrega IN ('Despachado', 'Em Trânsito')
  AND d.CodigoRastreio IS NOT NULL
ORDER BY d.idDelivery DESC;

-- ===============================================
-- Valor total recebido por método de pagamento
-- ===============================================
SELECT 
    p.Method AS MetodoPagamento,
    COUNT(op.idOrderPayment) AS TotalTransacoes,
    SUM(op.ValorPago) AS ValorTotal
FROM orderPayment op
JOIN payment p ON op.idPayment = p.idPayment
GROUP BY p.Method
ORDER BY ValorTotal DESC;

-- ===============================================
-- Produtos mais vendidos (quantidade total vendida)
-- ===============================================
SELECT 
    p.idProduct,
    p.Pname,
    SUM(po.PoQuantity) AS QuantidadeVendida
FROM product p
JOIN productOrder po ON p.idProduct = po.idPOproduct
GROUP BY p.idProduct, p.Pname
ORDER BY QuantidadeVendida DESC;

-- ===============================================
-- Clientes PF e PJ (consulta filtrando tipo)
-- ===============================================
SELECT 
    idClient,
    CONCAT(Fname, ' ', Lname) AS NomeCliente,
    TipoCliente,
    CPF,
    CNPJ
FROM clients
WHERE TipoCliente = 'PF'
ORDER BY NomeCliente;

-- ===============================================
-- Total de pedidos entregues e pendentes (relatório resumo)
-- ===============================================
SELECT 
    d.StatusEntrega,
    COUNT(d.idDelivery) AS QtdePedidos
FROM delivery d
GROUP BY d.StatusEntrega
ORDER BY QtdePedidos DESC;

-- ===============================================
-- Média de valor de pedidos por tipo de cliente (JOIN + derivado + HAVING)
-- ===============================================
SELECT 
    c.TipoCliente,
    ROUND(AVG(po.PoQuantity * po.UnitPrice),2) AS MediaValorPedidos
FROM clients c
JOIN orders o ON c.idClient = o.idOrderClient
JOIN productOrder po ON o.idOrder = po.idPOorder
GROUP BY c.TipoCliente
HAVING AVG(po.PoQuantity * po.UnitPrice) > 0;

-- ===============================================
-- Relação completa: Pedido, Cliente, Pagamento e Entrega
-- ===============================================
SELECT 
    o.idOrder,
    CONCAT(c.Fname, ' ', c.Lname) AS Cliente,
    p.Method AS MetodoPagamento,
    op.ValorPago,
    d.StatusEntrega,
    d.CodigoRastreio
FROM orders o
LEFT JOIN clients c ON o.idOrderClient = c.idClient
LEFT JOIN orderPayment op ON o.idOrder = op.idOrder
LEFT JOIN payment p ON op.idPayment = p.idPayment
LEFT JOIN delivery d ON o.idOrder = d.idOrder
ORDER BY o.idOrder DESC;

-- ===============================================
-- Estoque total por produto e localização (JOIN M:N)
-- ===============================================
SELECT 
    p.Pname AS Produto,
    sl.location AS Localizacao,
    SUM(st.Quantity) AS Estoque
FROM product p
JOIN storageLocation sl ON p.idProduct = sl.idLproduct
JOIN productStorage st ON sl.idLstorage = st.idProdStorage
GROUP BY p.Pname, sl.location
ORDER BY p.Pname;

-- ===============================================
-- Relação de clientes e suas formas de pagamento cadastradas
-- ===============================================
SELECT 
    c.idClient,
    CONCAT(c.Fname, ' ', c.Lname) AS Cliente,
    p.Method AS Metodo,
    cp.AliasName AS Apelido,
    cp.IsDefault
FROM clientPayment cp
JOIN clients c ON cp.idClient = c.idClient
JOIN payment p ON cp.idPayment = p.idPayment
ORDER BY Cliente;
