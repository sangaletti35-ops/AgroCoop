-- Consultas de leitura para os dados dos scripts 01 a 06.
-- Execute cada SELECT separadamente para comparar os resultados.
USE agrocoop;
SET NAMES utf8mb4;

-- 1. Há caracteres invisíveis nos CPFs?
-- Um CPF sem pontuação tem 11 dígitos. Em hexadecimal, 09 indica TAB.
-- TRIM remove espaços nas extremidades. REPLACE retira as tabulações.
-- A coluna cpf_limpo é uma prévia e não altera os registros.
SELECT nome, cpf, LENGTH(cpf) AS tamanho, HEX(cpf) AS hexadecimal,
       TRIM(REPLACE(cpf, CHAR(9), '')) AS cpf_limpo
FROM cooperado
ORDER BY nome;

-- 2. Quem é o proprietário de cada imóvel?
-- O endereço do cooperado pode diferir da localidade da propriedade.
-- O INNER JOIN retorna sete linhas, uma para cada propriedade.
SELECT cooperado.nome, cooperado.cpf, cooperado.endereco, propriedade.localidade
FROM cooperado
INNER JOIN propriedade ON cooperado.id = propriedade.id_cooperado
ORDER BY cooperado.nome, propriedade.id;

-- 3. Quantas propriedades tem cada cooperado com pelo menos uma propriedade?
-- Agrupar pelo ID evita reunir pessoas diferentes com o mesmo nome.
SELECT cooperado.nome, COUNT(propriedade.id) AS quantidade_propriedades
FROM cooperado
INNER JOIN propriedade ON cooperado.id = propriedade.id_cooperado
GROUP BY cooperado.id, cooperado.nome
ORDER BY quantidade_propriedades DESC, cooperado.nome;

-- 4. Qual é o perfil de preços de cada cooperativa com produtos?
-- Com os dados iniciais, a única cooperativa tem dez produtos e média de 24,42.
SELECT cooperativa.nome_cooperativa,
       COUNT(produto.id) AS quantidade_produtos,
       ROUND(AVG(produto.preco), 2) AS media_preco,
       MIN(produto.preco) AS preco_minimo,
       MAX(produto.preco) AS preco_maximo
FROM cooperativa
INNER JOIN produto ON cooperativa.Id = produto.id_cooperativa
GROUP BY cooperativa.Id, cooperativa.nome_cooperativa
ORDER BY quantidade_produtos DESC, cooperativa.nome_cooperativa;

-- 5. Quem possui mais de uma propriedade?
-- HAVING filtra os grupos após a contagem. Restam Carlos e Maria.
SELECT cooperado.nome, COUNT(propriedade.id) AS propriedades
FROM cooperado
INNER JOIN propriedade ON cooperado.id = propriedade.id_cooperado
GROUP BY cooperado.id, cooperado.nome
HAVING COUNT(propriedade.id) > 1
ORDER BY cooperado.nome;

-- 6. Entre os nomes iniciados por C, quem possui mais de uma propriedade?
-- WHERE filtra antes do agrupamento. HAVING verifica o total de cada grupo.
SELECT cooperado.nome, COUNT(propriedade.id) AS propriedades
FROM cooperado
INNER JOIN propriedade ON cooperado.id = propriedade.id_cooperado
WHERE cooperado.nome LIKE 'C%'
GROUP BY cooperado.id, cooperado.nome
HAVING COUNT(propriedade.id) > 1
ORDER BY cooperado.nome;
