CREATE DATABASE IF NOT EXISTS agrocoop;
USE agrocoop;

CREATE TABLE cooperativa (
    Id INT PRIMARY KEY AUTO_INCREMENT,
    endereco VARCHAR(255) NOT NULL,
    cnpj VARCHAR(255) NOT NULL,
    produtos VARCHAR(255),
    clientes VARCHAR(255),
    nome_cooperativa VARCHAR(100) NOT NULL,
    UNIQUE (cnpj)
);

CREATE TABLE cooperado (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(20) NOT NULL,
    endereco VARCHAR(100),
    UNIQUE (cpf)
);

CREATE TABLE propriedade (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_cooperado INT NOT NULL,
    localidade VARCHAR(100) NOT NULL
);

CREATE TABLE granja (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_propriedade INT NOT NULL,
    tipo_criacao VARCHAR(255),
    capacidade INT NOT NULL
);

CREATE TABLE lote (
    id INT PRIMARY KEY AUTO_INCREMENT,
    quantidade INT NOT NULL,
    data_entrada_saida DATETIME NOT NULL,
    valor_total FLOAT,
    lucro FLOAT,
    alimento VARCHAR(255),
    medicamento VARCHAR(255),
    id_granja INT NOT NULL
);

CREATE TABLE associacao (
    id INT PRIMARY KEY AUTO_INCREMENT,
    id_cooperativa INT NOT NULL,
    data_saida DATETIME,
    data_entrada DATETIME NOT NULL,
    conta VARCHAR(255),
    id_cooperado INT NOT NULL
);

ALTER TABLE propriedade
    ADD FOREIGN KEY (id_cooperado) REFERENCES cooperado(id);

ALTER TABLE granja
    ADD FOREIGN KEY (id_propriedade) REFERENCES propriedade(id);

ALTER TABLE lote
    ADD FOREIGN KEY (id_granja) REFERENCES granja(id);

ALTER TABLE associacao
    ADD FOREIGN KEY (id_cooperativa) REFERENCES cooperativa(id);

ALTER TABLE associacao
    ADD FOREIGN KEY (id_cooperado) REFERENCES cooperado(id);
