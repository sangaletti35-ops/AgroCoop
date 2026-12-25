-- Dados fictícios para uma base de estudo vazia. Execute o arquivo uma única vez,
-- na mesma conexão. Em caso de erro, interrompa a execução e use ROLLBACK.
USE agrocoop;
SET NAMES utf8mb4;

START TRANSACTION;

INSERT INTO cooperativa (nome_cooperativa, endereco, cnpj)
VALUES ('Cooperativa Vale do Oeste', 'Rua das Araucárias', '12345678000195');

-- Usa o identificador gerado nesta conexão, mesmo que ele seja diferente de 1.
SET @id_cooperativa = LAST_INSERT_ID();

INSERT INTO produto (nome, descricao, preco, id_cooperativa)
VALUES
    ('Bacon defumado', 'Bacon suíno defumado 500g', 24.90, @id_cooperativa),
    ('Linguiça toscana', 'Linguiça suína fresca 1kg', 22.50, @id_cooperativa),
    ('Linguiça colonial', 'Linguiça artesanal 500g', 18.90, @id_cooperativa),
    ('Costela suína', 'Costela suína congelada 1kg', 28.90, @id_cooperativa),
    ('Lombo suíno', 'Lombo suíno resfriado 1kg', 32.90, @id_cooperativa),
    ('Pernil suíno', 'Pernil suíno sem osso 1kg', 26.50, @id_cooperativa),
    ('Salame italiano', 'Salame curado 300g', 19.90, @id_cooperativa),
    ('Presunto cozido', 'Presunto suíno fatiado 500g', 17.90, @id_cooperativa),
    ('Banha suína', 'Banha suína refinada 1kg', 15.90, @id_cooperativa),
    ('Picanha suína', 'Picanha suína temperada 1kg', 35.90, @id_cooperativa);

COMMIT;
