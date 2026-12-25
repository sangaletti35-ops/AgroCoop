-- Consultas de leitura sobre o catálogo do AgroCoop.
USE agrocoop;
SET NAMES utf8mb4;

-- 1. Quais produtos custam mais de R$ 20,00?
SELECT * FROM produto
WHERE preco > 20.00;

-- 2. Liste o catálogo do menor para o maior preço.
SELECT * FROM produto
ORDER BY preco ASC, nome ASC;

-- 3. A faixa inclui os dois limites. Compare as duas formas de filtrar.
SELECT preco, nome FROM produto
WHERE preco >= 15.00 AND preco <= 25.00
ORDER BY preco DESC, nome ASC;

SELECT preco, nome FROM produto
WHERE preco BETWEEN 15.00 AND 25.00
ORDER BY preco DESC, nome ASC;

-- 4. Pesquise pelo início, por um trecho e pelo fim do nome.
SELECT * FROM produto WHERE nome LIKE 'Linguiça%';
SELECT * FROM produto WHERE nome LIKE '%suína%';
SELECT * FROM produto WHERE nome LIKE '%defumado';

-- 5. Resumo de preços. COUNT(*) inclui produtos sem preço.
-- MIN, MAX, AVG e SUM consideram apenas preços preenchidos.
-- A soma representa uma unidade de cada item com preço informado.
SELECT
    COUNT(*) AS produtos_cadastrados,
    MIN(preco) AS preço_mínimo,
    MAX(preco) AS preço_máximo,
    ROUND(AVG(preco), 2) AS média_valor_produtos,
    SUM(preco) AS preço_total
FROM produto;
