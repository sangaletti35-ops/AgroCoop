-- Dados fictícios para uma base de estudo após os scripts 01 a 05.
-- Execute uma única vez, com cooperado e propriedade vazias.
-- Se já cadastrou os dados pelo Workbench, avance para o script 07.
-- Os CPFs são identificadores de teste, sem validação dos dígitos.
USE agrocoop;
SET NAMES utf8mb4;

START TRANSACTION;

INSERT INTO cooperado (nome, cpf, endereco, email, telefone_contato)
VALUES
    ('Carlos Alberto Bianchi', '11111111101', 'Linha São José, Chapecó - SC', 'carlos@example.com', '49900000001'),
    ('Roberto Luiz Ferrari', '11111111102', 'Linha Santa Rita, Concórdia - SC', 'roberto@example.com', '49900000002'),
    ('Maria Helena Rossi', '11111111103', 'Linha Esperança, Seara - SC', 'maria@example.com', '49900000003'),
    ('João Pedro Bernardi', '11111111104', 'Linha São Paulo, Xaxim - SC', 'joao@example.com', '49900000004'),
    ('Antônio Carlos Martins', '11111111105', 'Linha Bonita, Xanxerê - SC', 'antonio@example.com', '49900000005');

-- Os IDs gerados podem variar entre instalações. O CPF é único e permite
-- localizar o proprietário sem presumir que a numeração começa em 1.
-- Nos cinco primeiros exemplos, a propriedade fica no endereço do cooperado.
INSERT INTO propriedade (id_cooperado, localidade)
SELECT id, endereco
FROM cooperado
WHERE cpf IN ('11111111101', '11111111102', '11111111103', '11111111104', '11111111105')
ORDER BY id;

-- Carlos e Maria têm uma segunda propriedade, em outra localidade.
INSERT INTO propriedade (id_cooperado, localidade)
VALUES
    ((SELECT id FROM cooperado WHERE cpf = '11111111101'), 'Linha Água Amarela, Chapecó - SC'),
    ((SELECT id FROM cooperado WHERE cpf = '11111111103'), 'Linha São Pedro, Seara - SC');

COMMIT;
