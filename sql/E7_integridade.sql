-- Demonstracao de Integridade do Hemocentro (E7)
-- Tres comandos que devem falhar ao serem executados individualmente no MariaDB

USE hemocentro;

-- Teste 1: Violacao de integridade referencial (FK)
-- Tenta inserir triagem para um id_doador inexistente (9999)
INSERT INTO triagem (id_doador, data_triagem, peso_kg, hemoglobina_g_dl, pressao_arterial, apto, motivo_reprovacao)
VALUES (9999, NOW(), 70.00, 14.00, '120x80', 1, NULL);

-- Teste 2: Violacao de chave (UNIQUE / PK)
-- Tenta cadastrar um novo doador com CPF ja existente ('11122233301')
INSERT INTO doador (nome, cpf, data_nascimento, sexo, tipo_sanguineo_cadastro, email, cidade)
VALUES ('Doador Duplicado Teste', '11122233301', '1992-01-10', 'M', 'O+', 'dup@email.com', 'Piracicaba');

-- Teste 3: Violacao de dominio (CHECK)
-- Tenta inserir triagem reprovada (apto = 0) sem informar o motivo_reprovacao (NULL)
INSERT INTO triagem (id_doador, data_triagem, peso_kg, hemoglobina_g_dl, pressao_arterial, apto, motivo_reprovacao)
VALUES (1, NOW(), 75.00, 14.50, '120x80', 0, NULL);
