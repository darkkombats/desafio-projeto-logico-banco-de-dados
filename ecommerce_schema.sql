-- Criação do Banco de Dados
CREATE DATABASE ecommerce;
USE ecommerce;

-- ==========================
-- TABELA: CLIENTE (PF e PJ)
-- ==========================
CREATE TABLE clients (
    idClient INT AUTO_INCREMENT PRIMARY KEY,
    Fname VARCHAR(15) NOT NULL,
    Minit VARCHAR(3),
    Lname VARCHAR(20),
    TipoCliente ENUM('PF','PJ') NOT NULL,
    CPF CHAR(11),
    CNPJ CHAR(15),
    Address VARCHAR(255),
    Email VARCHAR(100) UNIQUE,
    Phone CHAR(11),
    CONSTRAINT unique_cpf_client UNIQUE (CPF),
    CONSTRAINT unique_cnpj_client UNIQUE (CNPJ),
    CONSTRAINT chk_tipo_cliente CHECK (
        (TipoCliente = 'PF' AND CPF IS NOT NULL AND CNPJ IS NULL)
        OR
        (TipoCliente = 'PJ' AND CNPJ IS NOT NULL AND CPF IS NULL)
    )
);

-- ==========================
-- TABELA: PRODUTO
-- ==========================
CREATE TABLE product (
    idProduct INT AUTO_INCREMENT PRIMARY KEY,
    Pname VARCHAR(50) NOT NULL,
    Classification_kids BOOL DEFAULT FALSE,
    Category ENUM('Eletronico', 'Vestimenta', 'Brinquedos', 'Esportes', 'Alimentos','Veiculos') NOT NULL,
    Feedback FLOAT DEFAULT 0,
    Size VARCHAR(10),
    BasePrice DECIMAL(10,2) NOT NULL DEFAULT 0
);

-- ==========================
-- TABELA: PEDIDO
-- ==========================
CREATE TABLE orders (
    idOrder INT AUTO_INCREMENT PRIMARY KEY,
    idOrderClient INT NOT NULL,
    OrderStatus ENUM('Cancelado', 'Confirmado', 'Em Processamento', 'Pago', 'Enviado', 'Entregue') DEFAULT 'Em Processamento',
    OrderDescription VARCHAR(255),
    ShippingCost DECIMAL(10,2) DEFAULT 10,
    OrderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (idOrderClient) REFERENCES clients(idClient)
);

-- ==========================
-- TABELA: ESTOQUE
-- ==========================
CREATE TABLE productStorage (
    idProdStorage INT AUTO_INCREMENT PRIMARY KEY,
    StorageLocation VARCHAR(255),
    Quantity INT DEFAULT 0
);

-- ==========================
-- TABELA: FORNECEDOR
-- ==========================
CREATE TABLE supplier (
    idSupplier INT AUTO_INCREMENT PRIMARY KEY,
    SocialName VARCHAR(255) NOT NULL,
    CNPJ CHAR(15) NOT NULL,
    Contact CHAR(11) NOT NULL,
    Email VARCHAR(100),
    CONSTRAINT unique_supplier UNIQUE (CNPJ)
);

-- ==========================
-- TABELA: VENDEDOR
-- ==========================
CREATE TABLE seller (
    idSeller INT AUTO_INCREMENT PRIMARY KEY,
    SocialName VARCHAR(255) NOT NULL,
    AbstName VARCHAR(255),
    CNPJ CHAR(15),
    CPF CHAR(11),
    Location VARCHAR(255),
    Contact CHAR(11) NOT NULL,
    Email VARCHAR(100),
    CONSTRAINT unique_CNPJ_seller UNIQUE (CNPJ),
    CONSTRAINT unique_CPF_seller UNIQUE (CPF)
);

-- ==========================
-- RELAÇÃO M:N: PRODUTO / VENDEDOR
-- ==========================
CREATE TABLE productSeller (
    idPseller INT,
    idPproduct INT,
    ProdQuantity INT DEFAULT 1,
    PRIMARY KEY (idPseller, idPproduct),
    FOREIGN KEY (idPseller) REFERENCES seller(idSeller),
    FOREIGN KEY (idPproduct) REFERENCES product(idProduct)
);

-- ==========================
-- RELAÇÃO M:N: PRODUTO / PEDIDO
-- ==========================
CREATE TABLE productOrder (
    idPOproduct INT,
    idPOorder INT,
    PoQuantity INT DEFAULT 1,
    PoStatus ENUM('Disponivel', 'Sem Estoque') DEFAULT 'Disponivel',
    UnitPrice DECIMAL(10,2),
    PRIMARY KEY (idPOproduct, idPOorder),
    FOREIGN KEY (idPOproduct) REFERENCES product(idProduct),
    FOREIGN KEY (idPOorder) REFERENCES orders(idOrder)
);

-- ==========================
-- RELAÇÃO M:N: ESTOQUE / PRODUTO
-- ==========================
CREATE TABLE storageLocation (
    idLproduct INT,
    idLstorage INT,
    location VARCHAR(255) NOT NULL,
    PRIMARY KEY (idLproduct, idLstorage),
    FOREIGN KEY (idLproduct) REFERENCES product(idProduct),
    FOREIGN KEY (idLstorage) REFERENCES productStorage(idProdStorage)
);

-- ==========================
-- RELAÇÃO M:N: PRODUTO / FORNECEDOR
-- ==========================
CREATE TABLE ProductSupplier (
    idPsSupplier INT,
    idPsProduct INT,
    Quantity INT NOT NULL,
    SupplierPrice DECIMAL(10,2),
    LeadTimeDays INT,
    PRIMARY KEY (idPsSupplier, idPsProduct),
    FOREIGN KEY (idPsSupplier) REFERENCES supplier(idSupplier),
    FOREIGN KEY (idPsProduct) REFERENCES product(idProduct)
);

-- ==========================
-- TABELA: FORMA DE PAGAMENTO
-- ==========================
CREATE TABLE payment (
    idPayment INT AUTO_INCREMENT PRIMARY KEY,
    Method ENUM('CartaoCredito', 'Boleto', 'Pix', 'PayPal', 'Transferencia') NOT NULL,
    Description VARCHAR(100)
);

-- ==========================
-- RELAÇÃO: CLIENTE / PAGAMENTO (1:N)
-- ==========================
CREATE TABLE clientPayment (
    idClientPayment INT AUTO_INCREMENT PRIMARY KEY,
    idClient INT NOT NULL,
    idPayment INT NOT NULL,
    AliasName VARCHAR(50),
    IsDefault BOOLEAN DEFAULT 0,
    AddedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (idClient) REFERENCES clients(idClient),
    FOREIGN KEY (idPayment) REFERENCES payment(idPayment)
);

-- ==========================
-- TABELA: ENTREGA
-- ==========================
CREATE TABLE delivery (
    idDelivery INT AUTO_INCREMENT PRIMARY KEY,
    idOrder INT NOT NULL,
    StatusEntrega ENUM('Pendente','Despachado','Em Trânsito','Entregue','Devolvido') DEFAULT 'Pendente',
    CodigoRastreio VARCHAR(50),
    Transportadora VARCHAR(100),
    DataEnvio DATETIME,
    DataEntrega DATETIME,
    FOREIGN KEY (idOrder) REFERENCES orders(idOrder)
);

-- ==========================
-- TABELA: PAGAMENTOS DOS PEDIDOS
-- ==========================
CREATE TABLE orderPayment (
    idOrderPayment INT AUTO_INCREMENT PRIMARY KEY,
    idOrder INT NOT NULL,
    idPayment INT NOT NULL,
    ValorPago DECIMAL(10,2) NOT NULL,
    DataPagamento DATETIME DEFAULT CURRENT_TIMESTAMP,
    StatusPagamento ENUM('Pendente','Concluido','Falhou','Reembolsado') DEFAULT 'Pendente',
    FOREIGN KEY (idOrder) REFERENCES orders(idOrder),
    FOREIGN KEY (idPayment) REFERENCES payment(idPayment)
);

-- ==========================
-- VIEWS AUXILIARES (opcionais)
-- ==========================
CREATE VIEW vw_OrderTotal AS
SELECT 
    o.idOrder,
    c.Fname,
    c.Lname,
    SUM(po.PoQuantity * po.UnitPrice) AS TotalPedido
FROM orders o
JOIN clients c ON o.idOrderClient = c.idClient
JOIN productOrder po ON o.idOrder = po.idPOorder
GROUP BY o.idOrder, c.Fname, c.Lname;

CREATE VIEW vw_SupplierProduct AS
SELECT 
    s.SocialName AS Fornecedor,
    p.Pname AS Produto,
    ps.SupplierPrice,
    ps.Quantity
FROM supplier s
JOIN ProductSupplier ps ON s.idSupplier = ps.idPsSupplier
JOIN product p ON ps.idPsProduct = p.idProduct;