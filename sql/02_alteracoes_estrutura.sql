-- AgroCoop | 02 - Contatos dos cooperados e valores monetários
-- Execute uma única vez após 01_criacao_banco.sql, antes de inserir dados.
-- Se já fez as alterações manualmente, execute apenas os DESCRIBE finais.

USE agrocoop;

-- Antes: confira as colunas originais e os tipos dos valores do lote.
DESCRIBE cooperado;
DESCRIBE lote;

-- O e-mail é opcional e não pode se repetir quando informado.
-- O telefone é texto para preservar o sinal de + e os zeros à esquerda.
ALTER TABLE cooperado
    ADD COLUMN email VARCHAR(255) UNIQUE,
    ADD COLUMN telefone_contato VARCHAR(20);

-- As duas colunas passam a armazenar valores exatos com centavos.
ALTER TABLE lote
    MODIFY COLUMN valor_total DECIMAL(12,2),
    MODIFY COLUMN lucro DECIMAL(12,2);

-- Depois: email deve exibir UNI em Key e YES em Null.
-- Confira também o tamanho do telefone e as duas casas decimais do lote.
DESCRIBE cooperado;
DESCRIBE lote;
