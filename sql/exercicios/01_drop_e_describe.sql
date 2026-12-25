-- Exercício opcional e independente. Execute na mesma sessão do MySQL.
-- Somente a tabela temporária é modificada. Nenhum cadastro real é usado.
USE agrocoop;

CREATE TEMPORARY TABLE treino_contato_agrocoop (
    id INT PRIMARY KEY,
    telefone VARCHAR(255),
    teste VARCHAR(50)
);

DESCRIBE treino_contato_agrocoop;

ALTER TABLE treino_contato_agrocoop
    MODIFY COLUMN telefone VARCHAR(20);

ALTER TABLE treino_contato_agrocoop
    RENAME COLUMN telefone TO telefone_contato;

DESCRIBE treino_contato_agrocoop;

-- DROP COLUMN remove apenas a coluna indicada.
ALTER TABLE treino_contato_agrocoop
    DROP COLUMN teste;

-- Restam id e telefone_contato.
DESCRIBE treino_contato_agrocoop;

-- DROP TABLE remove a tabela inteira. TEMPORARY protege tabelas permanentes.
DROP TEMPORARY TABLE treino_contato_agrocoop;
