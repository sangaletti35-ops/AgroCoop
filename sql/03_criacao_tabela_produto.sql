-- Cada produto ocupa uma linha. A mesma cooperativa pode oferecer vários produtos.
-- A coluna original cooperativa.produtos permanece para preservar dados anteriores.
USE agrocoop;

CREATE TABLE produto (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    descricao VARCHAR(255),
    preco DECIMAL(12,2),
    id_cooperativa INT NOT NULL,
    CONSTRAINT fk_produto_cooperativa
        FOREIGN KEY (id_cooperativa) REFERENCES cooperativa(Id)
);
