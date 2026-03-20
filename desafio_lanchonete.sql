-- ==========================================
-- ESTRUTURA COMPLETA: LANCHONETE (POSTGRESQL)
-- ==========================================

-- 1. Tabela de Categorias
CREATE TABLE categorias (
    id_categoria SERIAL PRIMARY KEY,
    nome VARCHAR(50) NOT NULL
);

-- 2. Tabela de Clientes
CREATE TABLE clientes (
    id_cliente SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20)
);

-- 3. Tabela de Produtos (Note a vírgula antes de CONSTRAINT)
CREATE TABLE produtos (
    id_produto SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    preco DECIMAL(10, 2) NOT NULL,
    id_categoria INT,
    
    CONSTRAINT fk_produtos_categorias 
        FOREIGN KEY (id_categoria) 
        REFERENCES categorias(id_categoria) 
        ON DELETE CASCADE
);

-- 4. Tabela de Pedidos
CREATE TABLE pedidos (
    id_pedido SERIAL PRIMARY KEY,
    id_cliente INT,
    data_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'Pendente', 
    tipo_atendimento VARCHAR(20) NOT NULL,
    
    CONSTRAINT fk_pedidos_clientes 
        FOREIGN KEY (id_cliente) 
        REFERENCES clientes(id_cliente) 
        ON DELETE CASCADE
);

-- 5. Tabela de Itens (Note as vírgulas separando cada elemento)
CREATE TABLE itens_pedido (
    id_item SERIAL PRIMARY KEY,
    id_pedido INT,
    id_produto INT,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_unitario DECIMAL(10, 2) NOT NULL,
    
    CONSTRAINT fk_itens_pedidos 
        FOREIGN KEY (id_pedido) 
        REFERENCES pedidos(id_pedido) 
        ON DELETE CASCADE, -- VÍRGULA AQUI para separar as duas constraints
        
    CONSTRAINT fk_itens_produtos 
        FOREIGN KEY (id_produto) 
        REFERENCES produtos(id_produto) 
        ON DELETE CASCADE
);

-- Categorias e Produtos
INSERT INTO categorias (nome) VALUES ('Hambúrgueres'), ('Bebidas');

INSERT INTO produtos (nome, preco, id_categoria) VALUES 
('X-Burguer Especial', 25.00, 1),
('Suco de Laranja 500ml', 10.00, 2),
('Refrigerante Lata', 6.00, 2);

-- Clientes e Pedidos
INSERT INTO clientes (nome, telefone) VALUES ('Pedro Silva', '11988887777');

INSERT INTO pedidos (id_cliente, status, tipo_atendimento) 
VALUES (1, 'Finalizado', 'Local');

-- Itens do Pedido (1 X-Burguer e 2 Refrigerantes)
INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario) 
VALUES (1, 1, 1, 25.00), (1, 3, 2, 6.00);

-- Consulta: Extrato Detalhado do Pedido (Cupom)
SELECT 
    p.id_pedido,
    c.nome AS cliente,
    pr.nome AS produto,
    ip.quantidade,
    ip.preco_unitario,
    (ip.quantidade * ip.preco_unitario) AS subtotal
FROM pedidos p
JOIN clientes c ON p.id_cliente = c.id_cliente
JOIN itens_pedido ip ON p.id_pedido = ip.id_pedido
JOIN produtos pr ON ip.id_produto = pr.id_produto;

-- Consulta: Faturamento Total por Pedido
SELECT 
    p.id_pedido,
    c.nome AS cliente,
    SUM(ip.quantidade * ip.preco_unitario) AS valor_total
FROM pedidos p
JOIN clientes c ON p.id_cliente = c.id_cliente
JOIN itens_pedido ip ON p.id_pedido = ip.id_pedido
GROUP BY p.id_pedido, c.nome;

