**Professor:** Vinicius Bispo  
**Aluno:** Pedro Uva
**Data de Entrega:** 27 de março de 2026  

---

## 1. Análise do Cenário e Justificativa
O projeto consiste na digitalização do fluxo de pedidos de uma lanchonete em expansão que operava anteriormente com registros manuais. A desorganização e a perda de dados foram identificadas como os principais gargalos.

**Objetivos da Solução:**
- Centralizar o cadastro de produtos e preços.
- Organizar o fluxo de pedidos (Local vs. Retirada).
- Garantir a integridade referencial para evitar erros de registro.
- Facilitar a extração de relatórios de vendas.

---

## 2. Estrutura do Banco de Dados (PostgreSQL)

A solução foi estruturada em 5 entidades principais, utilizando **Constraints** explícitas para garantir que nenhum item seja vendido sem um produto existente ou vinculado a um pedido inexistente.

### Principais Regras de Negócio Implementadas:
* **FOREIGN KEY & REFERENCES:** Utilizadas para conectar `Produtos` a `Categorias`, `Pedidos` a `Clientes` e os `Itens` aos seus respectivos `Pedidos`.
* **ON DELETE CASCADE:** Implementado para que, caso um pedido ou produto seja removido, seus registros dependentes (como os itens do pedido) sejam excluídos automaticamente, mantendo a consistência do banco.
* **CHECK Constraints:** Aplicada na coluna `quantidade` da tabela `itens_pedido` para garantir que nenhuma venda seja registrada com valor zero ou negativo.

---

## 3. Script de Construção (DDL)

```sql
-- Criação das Tabelas com Constraints Nomeadas
CREATE TABLE categorias (
    id_categoria SERIAL PRIMARY KEY,
    nome VARCHAR(50) NOT NULL
);

CREATE TABLE clientes (
    id_cliente SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20)
);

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

CREATE TABLE itens_pedido (
    id_item SERIAL PRIMARY KEY,
    id_pedido INT,
    id_produto INT,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_unitario DECIMAL(10, 2) NOT NULL,
    CONSTRAINT fk_itens_pedidos 
        FOREIGN KEY (id_pedido) 
        REFERENCES pedidos(id_pedido) 
        ON DELETE CASCADE,
    CONSTRAINT fk_itens_produtos 
        FOREIGN KEY (id_produto) 
        REFERENCES produtos(id_produto) 
        ON DELETE CASCADE
);
```

## 4. Representação Visual da Estrutura (DER) 

A modelagem visual abaixo, gerada no pgAdmin 4, ilustra as entidades e seus relacionamentos (1:N), garantindo que um cliente possa ter múltiplos pedidos e um pedido possa conter múltiplos produtos. 

![Diagrama de Entidade-Relacionamento (DER) da Lanchonete](desafio.lanchonete.png)

## 5. Inserção de Dados de Exemplo (DML)

SQL

```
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
```

## 6. Consultas de Demonstração (DQL)

As consultas abaixo resolvem o problema de falta de organização e controle:
### A) Extrato Detalhado do Pedido (Cupom)

Exibe exatamente o que foi vendido, para quem e qual o subtotal de cada item.

SQL

```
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
```

### B) Faturamento Total por Pedido

Essencial para o fechamento do caixa da lanchonete.

SQL

```
SELECT 
    p.id_pedido,
    c.nome AS cliente,
    SUM(ip.quantidade * ip.preco_unitario) AS valor_total
FROM pedidos p
JOIN clientes c ON p.id_cliente = c.id_cliente
JOIN itens_pedido ip ON p.id_pedido = ip.id_pedido
GROUP BY p.id_pedido, c.nome;
```