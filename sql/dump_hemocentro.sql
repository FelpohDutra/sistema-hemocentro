-- Dump portatil do banco de dados Hemocentro (Estrutura + Dados)
-- Compativel com MariaDB (XAMPP) e MySQL Workbench

SET NAMES utf8mb4;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO';

-- Script DDL do Sistema de Controle de Hemocentro (E4)
-- Banco alvo: MariaDB (XAMPP) / MySQL Workbench

DROP DATABASE IF EXISTS hemocentro;
CREATE DATABASE hemocentro
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_general_ci;

USE hemocentro;

-- Tabela de dominio com os 8 tipos sanguineos ABO/Rh
CREATE TABLE tipo_sanguineo (
    codigo VARCHAR(3) NOT NULL,
    PRIMARY KEY (codigo),
    CONSTRAINT chk_tipo_sanguineo CHECK (codigo IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'))
) ENGINE=InnoDB;

-- Tabela de dominio para compatibilidade transfusional (doador -> receptor)
CREATE TABLE compatibilidade_sanguinea (
    tipo_doador VARCHAR(3) NOT NULL,
    tipo_receptor VARCHAR(3) NOT NULL,
    PRIMARY KEY (tipo_doador, tipo_receptor),
    CONSTRAINT fk_comp_doador FOREIGN KEY (tipo_doador) REFERENCES tipo_sanguineo (codigo),
    CONSTRAINT fk_comp_receptor FOREIGN KEY (tipo_receptor) REFERENCES tipo_sanguineo (codigo)
) ENGINE=InnoDB;

-- Regras de intervalo minimo entre doacoes por sexo biologico
CREATE TABLE regra_intervalo_doacao (
    sexo CHAR(1) NOT NULL,
    intervalo_min_dias INT NOT NULL,
    max_doacoes_ano INT NOT NULL,
    PRIMARY KEY (sexo),
    CONSTRAINT chk_regra_sexo CHECK (sexo IN ('M', 'F')),
    CONSTRAINT chk_regra_dias CHECK (intervalo_min_dias > 0),
    CONSTRAINT chk_regra_max CHECK (max_doacoes_ano > 0)
) ENGINE=InnoDB;

-- Cadastro de doadores (idade calculada em consulta, sem coluna derivada)
CREATE TABLE doador (
    id_doador INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(120) NOT NULL,
    cpf CHAR(11) NOT NULL,
    data_nascimento DATE NOT NULL,
    sexo CHAR(1) NOT NULL,
    tipo_sanguineo_cadastro VARCHAR(3) NULL,
    email VARCHAR(120) NULL,
    cidade VARCHAR(80) NOT NULL,
    PRIMARY KEY (id_doador),
    CONSTRAINT uq_doador_cpf UNIQUE (cpf),
    CONSTRAINT fk_doador_sexo FOREIGN KEY (sexo) REFERENCES regra_intervalo_doacao (sexo),
    CONSTRAINT fk_doador_tipo FOREIGN KEY (tipo_sanguineo_cadastro) REFERENCES tipo_sanguineo (codigo)
) ENGINE=InnoDB;

-- Atributo multivalorado de telefones do doador
CREATE TABLE doador_telefone (
    id_doador INT NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_doador, telefone),
    CONSTRAINT fk_tel_doador FOREIGN KEY (id_doador) REFERENCES doador (id_doador) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Triagem clinica: pode aprovar (apto=1) ou reprovar (apto=0 com motivo obrigatorio)
CREATE TABLE triagem (
    id_triagem INT NOT NULL AUTO_INCREMENT,
    id_doador INT NOT NULL,
    data_triagem DATETIME NOT NULL,
    peso_kg DECIMAL(5,2) NOT NULL,
    hemoglobina_g_dl DECIMAL(4,2) NOT NULL,
    pressao_arterial VARCHAR(15) NOT NULL,
    apto TINYINT(1) NOT NULL,
    motivo_reprovacao VARCHAR(120) NULL,
    PRIMARY KEY (id_triagem),
    CONSTRAINT fk_triagem_doador FOREIGN KEY (id_doador) REFERENCES doador (id_doador),
    CONSTRAINT chk_triagem_peso CHECK (peso_kg > 0),
    CONSTRAINT chk_triagem_hb CHECK (hemoglobina_g_dl > 0),
    CONSTRAINT chk_triagem_apto CHECK (apto IN (0, 1)),
    CONSTRAINT chk_triagem_motivo CHECK (
        (apto = 1 AND motivo_reprovacao IS NULL) OR
        (apto = 0 AND motivo_reprovacao IS NOT NULL)
    )
) ENGINE=InnoDB;

-- Doacao efetivada a partir de uma triagem
CREATE TABLE doacao (
    id_doacao INT NOT NULL AUTO_INCREMENT,
    id_triagem INT NOT NULL,
    data_doacao DATETIME NOT NULL,
    local_coleta VARCHAR(100) NOT NULL,
    responsavel_coleta VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_doacao),
    CONSTRAINT uq_doacao_triagem UNIQUE (id_triagem),
    CONSTRAINT fk_doacao_triagem FOREIGN KEY (id_triagem) REFERENCES triagem (id_triagem)
) ENGINE=InnoDB;

-- Bolsa coletada: tipo_sanguineo_confirmado e a fonte oficial do estoque
CREATE TABLE bolsa (
    id_bolsa INT NOT NULL AUTO_INCREMENT,
    id_doacao INT NOT NULL,
    codigo_etiqueta VARCHAR(30) NOT NULL,
    volume_ml INT NOT NULL,
    data_coleta DATE NOT NULL,
    tipo_sanguineo_confirmado VARCHAR(3) NOT NULL,
    divergencia_tipagem TINYINT(1) NOT NULL DEFAULT 0,
    status_bolsa VARCHAR(20) NOT NULL DEFAULT 'EM_ANALISE',
    PRIMARY KEY (id_bolsa),
    CONSTRAINT uq_bolsa_doacao UNIQUE (id_doacao),
    CONSTRAINT uq_bolsa_etiqueta UNIQUE (codigo_etiqueta),
    CONSTRAINT fk_bolsa_doacao FOREIGN KEY (id_doacao) REFERENCES doacao (id_doacao),
    CONSTRAINT fk_bolsa_tipo FOREIGN KEY (tipo_sanguineo_confirmado) REFERENCES tipo_sanguineo (codigo),
    CONSTRAINT chk_bolsa_volume CHECK (volume_ml BETWEEN 300 AND 550),
    CONSTRAINT chk_bolsa_div CHECK (divergencia_tipagem IN (0, 1)),
    CONSTRAINT chk_bolsa_status CHECK (status_bolsa IN ('EM_ANALISE', 'PROCESSADA', 'DESCARTADA'))
) ENGINE=InnoDB;

-- Superclasse da especializacao total e exclusiva de hemocomponentes
CREATE TABLE hemocomponente (
    id_hemocomponente INT NOT NULL AUTO_INCREMENT,
    id_bolsa INT NOT NULL,
    tipo_componente VARCHAR(20) NOT NULL,
    volume_ml INT NOT NULL,
    data_processamento DATE NOT NULL,
    data_validade DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'QUARENTENA',
    PRIMARY KEY (id_hemocomponente),
    CONSTRAINT uq_hemo_bolsa_tipo UNIQUE (id_bolsa, tipo_componente),
    CONSTRAINT fk_hemo_bolsa FOREIGN KEY (id_bolsa) REFERENCES bolsa (id_bolsa),
    CONSTRAINT chk_hemo_tipo CHECK (tipo_componente IN ('HEMACIAS', 'PLASMA', 'PLAQUETAS')),
    CONSTRAINT chk_hemo_vol CHECK (volume_ml > 0),
    CONSTRAINT chk_hemo_validade CHECK (data_validade > data_processamento),
    CONSTRAINT chk_hemo_status CHECK (status IN ('QUARENTENA', 'DISPONIVEL', 'LIBERADO', 'DESCARTADO'))
) ENGINE=InnoDB;

-- Subclasse: concentrado de hemacias
CREATE TABLE concentrado_hemacias (
    id_hemocomponente INT NOT NULL,
    hematocrito_pct DECIMAL(4,1) NOT NULL,
    solucao_conservante VARCHAR(30) NOT NULL,
    temp_armazenamento VARCHAR(30) NOT NULL DEFAULT '2C a 6C',
    PRIMARY KEY (id_hemocomponente),
    CONSTRAINT fk_ch_hemo FOREIGN KEY (id_hemocomponente) REFERENCES hemocomponente (id_hemocomponente) ON DELETE CASCADE,
    CONSTRAINT chk_ch_ht CHECK (hematocrito_pct BETWEEN 50.0 AND 80.0)
) ENGINE=InnoDB;

-- Subclasse: plasma fresco congelado
CREATE TABLE plasma (
    id_hemocomponente INT NOT NULL,
    congelamento_horas INT NOT NULL,
    temp_armazenamento VARCHAR(30) NOT NULL DEFAULT '-20C ou inferior',
    PRIMARY KEY (id_hemocomponente),
    CONSTRAINT fk_pl_hemo FOREIGN KEY (id_hemocomponente) REFERENCES hemocomponente (id_hemocomponente) ON DELETE CASCADE,
    CONSTRAINT chk_pl_cong CHECK (congelamento_horas > 0 AND congelamento_horas <= 24)
) ENGINE=InnoDB;

-- Subclasse: concentrado de plaquetas
CREATE TABLE plaquetas (
    id_hemocomponente INT NOT NULL,
    contagem_plaquetas VARCHAR(30) NOT NULL,
    agitacao_continua TINYINT(1) NOT NULL DEFAULT 1,
    temp_armazenamento VARCHAR(30) NOT NULL DEFAULT '20C a 24C',
    PRIMARY KEY (id_hemocomponente),
    CONSTRAINT fk_pq_hemo FOREIGN KEY (id_hemocomponente) REFERENCES hemocomponente (id_hemocomponente) ON DELETE CASCADE,
    CONSTRAINT chk_pq_agit CHECK (agitacao_continua IN (0, 1))
) ENGINE=InnoDB;

-- Catalogo de exames sorologicos e imuno-hematologicos
CREATE TABLE exame_sorologico (
    id_exame INT NOT NULL AUTO_INCREMENT,
    nome_exame VARCHAR(80) NOT NULL,
    descricao VARCHAR(200) NULL,
    PRIMARY KEY (id_exame),
    CONSTRAINT uq_exame_nome UNIQUE (nome_exame)
) ENGINE=InnoDB;

-- Entidade associativa N:N entre bolsa e exame_sorologico
CREATE TABLE resultado_exame (
    id_resultado_exame INT NOT NULL AUTO_INCREMENT,
    id_bolsa INT NOT NULL,
    id_exame INT NOT NULL,
    data_exame DATETIME NOT NULL,
    resultado VARCHAR(20) NOT NULL,
    lote_reagente VARCHAR(40) NOT NULL,
    responsavel_tecnico VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_resultado_exame),
    CONSTRAINT uq_res_bolsa_exame UNIQUE (id_bolsa, id_exame),
    CONSTRAINT fk_res_bolsa FOREIGN KEY (id_bolsa) REFERENCES bolsa (id_bolsa),
    CONSTRAINT fk_res_exame FOREIGN KEY (id_exame) REFERENCES exame_sorologico (id_exame),
    CONSTRAINT chk_res_valor CHECK (resultado IN ('NAO_REAGENTE', 'REAGENTE', 'INCONCLUSIVO'))
) ENGINE=InnoDB;

-- Hospitais conveniados
CREATE TABLE hospital (
    id_hospital INT NOT NULL AUTO_INCREMENT,
    nome VARCHAR(120) NOT NULL,
    cnpj CHAR(14) NOT NULL,
    cidade VARCHAR(80) NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    conveniado TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (id_hospital),
    CONSTRAINT uq_hospital_cnpj UNIQUE (cnpj),
    CONSTRAINT chk_hospital_conv CHECK (conveniado IN (0, 1))
) ENGINE=InnoDB;

-- Requisicoes de hemocomponentes feitas pelos hospitais
CREATE TABLE requisicao (
    id_requisicao INT NOT NULL AUTO_INCREMENT,
    id_hospital INT NOT NULL,
    data_requisicao DATETIME NOT NULL,
    prioridade VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ABERTA',
    PRIMARY KEY (id_requisicao),
    CONSTRAINT fk_req_hospital FOREIGN KEY (id_hospital) REFERENCES hospital (id_hospital),
    CONSTRAINT chk_req_prio CHECK (prioridade IN ('ROTINA', 'URGENTE', 'EMERGENCIA')),
    CONSTRAINT chk_req_status CHECK (status IN ('ABERTA', 'ATENDIDA_PARCIAL', 'ATENDIDA', 'CANCELADA'))
) ENGINE=InnoDB;

-- Entidade fraca: itens da requisicao
CREATE TABLE item_requisicao (
    id_requisicao INT NOT NULL,
    numero_item INT NOT NULL,
    tipo_componente VARCHAR(20) NOT NULL,
    tipo_sanguineo VARCHAR(3) NOT NULL,
    quantidade_solicitada INT NOT NULL,
    PRIMARY KEY (id_requisicao, numero_item),
    CONSTRAINT fk_item_req FOREIGN KEY (id_requisicao) REFERENCES requisicao (id_requisicao) ON DELETE CASCADE,
    CONSTRAINT fk_item_tipo FOREIGN KEY (tipo_sanguineo) REFERENCES tipo_sanguineo (codigo),
    CONSTRAINT chk_item_num CHECK (numero_item > 0),
    CONSTRAINT chk_item_comp CHECK (tipo_componente IN ('HEMACIAS', 'PLASMA', 'PLAQUETAS')),
    CONSTRAINT chk_item_qtd CHECK (quantidade_solicitada > 0)
) ENGINE=InnoDB;

-- Liberacoes de hemocomponentes disponiveis para requisicoes
CREATE TABLE liberacao (
    id_liberacao INT NOT NULL AUTO_INCREMENT,
    id_requisicao INT NOT NULL,
    id_hemocomponente INT NOT NULL,
    data_liberacao DATETIME NOT NULL,
    responsavel_liberacao VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_liberacao),
    CONSTRAINT uq_lib_hemo UNIQUE (id_hemocomponente),
    CONSTRAINT fk_lib_req FOREIGN KEY (id_requisicao) REFERENCES requisicao (id_requisicao),
    CONSTRAINT fk_lib_hemo FOREIGN KEY (id_hemocomponente) REFERENCES hemocomponente (id_hemocomponente)
) ENGINE=InnoDB;

-- Descartes de bolsas ou hemocomponentes (com motivo e vinculo opcional ao exame reagente)
CREATE TABLE descarte (
    id_descarte INT NOT NULL AUTO_INCREMENT,
    id_bolsa INT NULL,
    id_hemocomponente INT NULL,
    id_resultado_exame_motivo INT NULL,
    data_descarte DATETIME NOT NULL,
    motivo_descarte VARCHAR(30) NOT NULL,
    observacao VARCHAR(200) NULL,
    PRIMARY KEY (id_descarte),
    CONSTRAINT uq_desc_hemo UNIQUE (id_hemocomponente),
    CONSTRAINT fk_desc_bolsa FOREIGN KEY (id_bolsa) REFERENCES bolsa (id_bolsa),
    CONSTRAINT fk_desc_hemo FOREIGN KEY (id_hemocomponente) REFERENCES hemocomponente (id_hemocomponente),
    CONSTRAINT fk_desc_res FOREIGN KEY (id_resultado_exame_motivo) REFERENCES resultado_exame (id_resultado_exame),
    CONSTRAINT chk_desc_alvo CHECK (id_bolsa IS NOT NULL OR id_hemocomponente IS NOT NULL),
    CONSTRAINT chk_desc_motivo CHECK (motivo_descarte IN ('SOROLOGIA_REAGENTE', 'VALIDADE_VENCIDA', 'VOLUME_INSUFICIENTE', 'AVARIA_BOLSA', 'OUTRO'))
) ENGINE=InnoDB;

-- Carga de dados inicial do Hemocentro (E5)
-- Datas relativas a CURDATE() para manter vencimentos e intervalos atualizados

USE hemocentro;

-- 1. Tipos sanguineos (8 registros)
INSERT INTO tipo_sanguineo (codigo) VALUES
('A+'), ('A-'), ('B+'), ('B-'), ('AB+'), ('AB-'), ('O+'), ('O-');

-- 2. Compatibilidade sanguinea ABO/Rh para concentrado de hemacias (27 combinacoes)
INSERT INTO compatibilidade_sanguinea (tipo_doador, tipo_receptor) VALUES
('O-', 'O-'), ('O-', 'O+'), ('O-', 'A-'), ('O-', 'A+'), ('O-', 'B-'), ('O-', 'B+'), ('O-', 'AB-'), ('O-', 'AB+'),
('O+', 'O+'), ('O+', 'A+'), ('O+', 'B+'), ('O+', 'AB+'),
('A-', 'A-'), ('A-', 'A+'), ('A-', 'AB-'), ('A-', 'AB+'),
('A+', 'A+'), ('A+', 'AB+'),
('B-', 'B-'), ('B-', 'B+'), ('B-', 'AB-'), ('B-', 'AB+'),
('B+', 'B+'), ('B+', 'AB+'),
('AB-', 'AB-'), ('AB-', 'AB+'),
('AB+', 'AB+');

-- 3. Regras de intervalo minimo entre doacoes por sexo
INSERT INTO regra_intervalo_doacao (sexo, intervalo_min_dias, max_doacoes_ano) VALUES
('M', 60, 4),
('F', 90, 3);

-- 4. Doadores (12 registros: homens, mulheres, nunca doou, dentro e fora do intervalo)
INSERT INTO doador (id_doador, nome, cpf, data_nascimento, sexo, tipo_sanguineo_cadastro, email, cidade) VALUES
(1, 'Lucas Ferreira Silva', '11122233301', '1990-04-12', 'M', 'O+', 'lucas.silva@email.com', 'Piracicaba'),
(2, 'Mariana Costa Oliveira', '11122233302', '1994-08-25', 'F', 'A+', 'mariana.costa@email.com', 'Piracicaba'),
(3, 'Rafael Almeida Souza', '11122233303', '1987-11-03', 'M', 'O-', 'rafael.souza@email.com', 'Americana'),
(4, 'Camila Rodrigues Lima', '11122233304', '1998-01-19', 'F', 'B+', 'camila.lima@email.com', 'Limeira'),
(5, 'Bruno Henrique Santos', '11122233305', '1985-06-30', 'M', 'A-', 'bruno.santos@email.com', 'Piracicaba'),
(6, 'Juliana Martins Pereira', '11122233306', '1992-09-14', 'F', 'AB+', 'juliana.pereira@email.com', 'Rio Claro'),
(7, 'Gabriel Nogueira Dias', '11122233307', '2000-03-08', 'M', NULL, 'gabriel.dias@email.com', 'Piracicaba'),
(8, 'Fernanda Ribeiro Gomes', '11122233308', '1996-12-21', 'F', 'O+', 'fernanda.gomes@email.com', 'Santa Barbara'),
(9, 'Diego Carvalho Rocha', '11122233309', '1989-07-17', 'M', 'B-', 'diego.rocha@email.com', 'Piracicaba'),
(10, 'Patricia Mendes Araujo', '11122233310', '1991-02-28', 'F', 'A-', 'patricia.araujo@email.com', 'Limeira'),
(11, 'Thiago Barbosa Nunes', '11122233311', '1995-10-05', 'M', 'AB-', NULL, 'Americana'),
(12, 'Aline Cardoso Teixeira', '11122233312', '1993-05-11', 'F', 'O-', 'aline.teixeira@email.com', 'Piracicaba');

-- 5. Telefones dos doadores (15 registros, cobrindo atributo multivalorado)
INSERT INTO doador_telefone (id_doador, telefone) VALUES
(1, '19991001101'), (1, '1934221101'),
(2, '19992002202'),
(3, '19993003303'), (3, '1934613303'),
(4, '19994004404'),
(5, '19995005505'),
(6, '19996006606'), (6, '1935246606'),
(7, '19997007707'),
(8, '19998008808'),
(9, '19999009909'),
(10, '19981001010'),
(11, '19982001111'),
(12, '19983001212');

-- 6. Triagens clinicas (17 registros: 13 aptas + 4 reprovadas sem doacao)
INSERT INTO triagem (id_triagem, id_doador, data_triagem, peso_kg, hemoglobina_g_dl, pressao_arterial, apto, motivo_reprovacao) VALUES
(1, 1, DATE_SUB(NOW(), INTERVAL 180 DAY), 78.00, 14.60, '120x80', 1, NULL),
(2, 2, DATE_SUB(NOW(), INTERVAL 210 DAY), 61.50, 13.10, '110x70', 1, NULL),
(3, 1, DATE_SUB(NOW(), INTERVAL 95 DAY), 78.50, 14.80, '120x80', 1, NULL),
(4, 2, DATE_SUB(NOW(), INTERVAL 100 DAY), 62.00, 13.20, '110x70', 1, NULL),
(5, 3, DATE_SUB(NOW(), INTERVAL 70 DAY), 81.20, 15.10, '120x80', 1, NULL),
(6, 4, DATE_SUB(NOW(), INTERVAL 50 DAY), 59.40, 13.00, '115x75', 1, NULL),
(7, 5, DATE_SUB(NOW(), INTERVAL 35 DAY), 74.00, 14.50, '120x80', 1, NULL),
(8, 6, DATE_SUB(NOW(), INTERVAL 25 DAY), 65.50, 13.40, '110x70', 1, NULL),
(9, 7, DATE_SUB(NOW(), INTERVAL 20 DAY), 70.00, 14.20, '120x80', 1, NULL),
(10, 8, DATE_SUB(NOW(), INTERVAL 15 DAY), 61.30, 13.10, '110x70', 1, NULL),
(11, 9, DATE_SUB(NOW(), INTERVAL 10 DAY), 84.00, 15.00, '125x80', 1, NULL),
(12, 3, DATE_SUB(NOW(), INTERVAL 8 DAY), 81.00, 14.90, '120x80', 1, NULL),
(13, 10, DATE_SUB(NOW(), INTERVAL 2 DAY), 63.80, 13.50, '120x80', 1, NULL),
(14, 11, DATE_SUB(NOW(), INTERVAL 18 DAY), 47.50, 14.10, '110x70', 0, 'Peso abaixo de 50 kg'),
(15, 12, DATE_SUB(NOW(), INTERVAL 14 DAY), 58.00, 11.20, '110x70', 0, 'Hemoglobina abaixo do minimo'),
(16, 1, DATE_SUB(NOW(), INTERVAL 12 DAY), 79.00, 14.70, '160x100', 0, 'Hipertensao arterial na triagem'),
(17, 4, DATE_SUB(NOW(), INTERVAL 5 DAY), 60.00, 13.30, '120x80', 0, 'Tatuagem recente ha menos de 12 meses');

-- 7. Doacoes (13 registros ligados apenas as triagens 1..13 aprovadas)
INSERT INTO doacao (id_doacao, id_triagem, data_doacao, local_coleta, responsavel_coleta) VALUES
(1, 1, DATE_SUB(NOW(), INTERVAL 180 DAY), 'Sede Piracicaba', 'Enf. Carla Nogueira'),
(2, 2, DATE_SUB(NOW(), INTERVAL 210 DAY), 'Sede Piracicaba', 'Enf. Carla Nogueira'),
(3, 3, DATE_SUB(NOW(), INTERVAL 95 DAY), 'Sede Piracicaba', 'Enf. Carla Nogueira'),
(4, 4, DATE_SUB(NOW(), INTERVAL 100 DAY), 'Sede Piracicaba', 'Enf. Carla Nogueira'),
(5, 5, DATE_SUB(NOW(), INTERVAL 70 DAY), 'Unidade Movel Americana', 'Enf. Paulo Mendes'),
(6, 6, DATE_SUB(NOW(), INTERVAL 50 DAY), 'Sede Piracicaba', 'Enf. Carla Nogueira'),
(7, 7, DATE_SUB(NOW(), INTERVAL 35 DAY), 'Sede Piracicaba', 'Enf. Beatriz Alves'),
(8, 8, DATE_SUB(NOW(), INTERVAL 25 DAY), 'Sede Piracicaba', 'Enf. Beatriz Alves'),
(9, 9, DATE_SUB(NOW(), INTERVAL 20 DAY), 'Sede Piracicaba', 'Enf. Carla Nogueira'),
(10, 10, DATE_SUB(NOW(), INTERVAL 15 DAY), 'Unidade Movel Santa Barbara', 'Enf. Paulo Mendes'),
(11, 11, DATE_SUB(NOW(), INTERVAL 10 DAY), 'Sede Piracicaba', 'Enf. Beatriz Alves'),
(12, 12, DATE_SUB(NOW(), INTERVAL 8 DAY), 'Unidade Movel Americana', 'Enf. Paulo Mendes'),
(13, 13, DATE_SUB(NOW(), INTERVAL 2 DAY), 'Sede Piracicaba', 'Enf. Carla Nogueira');

-- 8. Bolsas coletadas (13 registros)
-- Bolsa 9 confirma O+ para doador sem tipo no cadastro; Bolsa 10 diverge do cadastro O+ -> A+
-- Bolsa 11 descartada por sorologia reagente; Bolsa 12 descartada por avaria na coleta; Bolsa 13 em analise
INSERT INTO bolsa (id_bolsa, id_doacao, codigo_etiqueta, volume_ml, data_coleta, tipo_sanguineo_confirmado, divergencia_tipagem, status_bolsa) VALUES
(1, 1, 'BOL-2026-0001', 450, DATE_SUB(CURDATE(), INTERVAL 180 DAY), 'O+', 0, 'PROCESSADA'),
(2, 2, 'BOL-2026-0002', 440, DATE_SUB(CURDATE(), INTERVAL 210 DAY), 'A+', 0, 'PROCESSADA'),
(3, 3, 'BOL-2026-0003', 450, DATE_SUB(CURDATE(), INTERVAL 95 DAY), 'O+', 0, 'PROCESSADA'),
(4, 4, 'BOL-2026-0004', 440, DATE_SUB(CURDATE(), INTERVAL 100 DAY), 'A+', 0, 'PROCESSADA'),
(5, 5, 'BOL-2026-0005', 460, DATE_SUB(CURDATE(), INTERVAL 70 DAY), 'O-', 0, 'PROCESSADA'),
(6, 6, 'BOL-2026-0006', 430, DATE_SUB(CURDATE(), INTERVAL 50 DAY), 'B+', 0, 'PROCESSADA'),
(7, 7, 'BOL-2026-0007', 450, DATE_SUB(CURDATE(), INTERVAL 35 DAY), 'A-', 0, 'PROCESSADA'),
(8, 8, 'BOL-2026-0008', 450, DATE_SUB(CURDATE(), INTERVAL 25 DAY), 'AB+', 0, 'PROCESSADA'),
(9, 9, 'BOL-2026-0009', 445, DATE_SUB(CURDATE(), INTERVAL 20 DAY), 'O+', 0, 'PROCESSADA'),
(10, 10, 'BOL-2026-0010', 450, DATE_SUB(CURDATE(), INTERVAL 15 DAY), 'A+', 1, 'PROCESSADA'),
(11, 11, 'BOL-2026-0011', 450, DATE_SUB(CURDATE(), INTERVAL 10 DAY), 'B-', 0, 'DESCARTADA'),
(12, 12, 'BOL-2026-0012', 420, DATE_SUB(CURDATE(), INTERVAL 8 DAY), 'O-', 0, 'DESCARTADA'),
(13, 13, 'BOL-2026-0013', 440, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 'A-', 0, 'EM_ANALISE');

-- 9. Hemocomponentes (30 registros: bolsas 1..10 geram 10 HEMACIAS, 10 PLASMA, 10 PLAQUETAS)
INSERT INTO hemocomponente (id_hemocomponente, id_bolsa, tipo_componente, volume_ml, data_processamento, data_validade, status) VALUES
(1, 1, 'HEMACIAS', 260, DATE_SUB(CURDATE(), INTERVAL 180 DAY), DATE_SUB(CURDATE(), INTERVAL 138 DAY), 'LIBERADO'),
(2, 1, 'PLASMA', 180, DATE_SUB(CURDATE(), INTERVAL 180 DAY), DATE_ADD(CURDATE(), INTERVAL 185 DAY), 'LIBERADO'),
(3, 1, 'PLAQUETAS', 55, DATE_SUB(CURDATE(), INTERVAL 180 DAY), DATE_SUB(CURDATE(), INTERVAL 175 DAY), 'DESCARTADO'),

(4, 2, 'HEMACIAS', 255, DATE_SUB(CURDATE(), INTERVAL 210 DAY), DATE_SUB(CURDATE(), INTERVAL 168 DAY), 'DESCARTADO'),
(5, 2, 'PLASMA', 175, DATE_SUB(CURDATE(), INTERVAL 210 DAY), DATE_ADD(CURDATE(), INTERVAL 155 DAY), 'LIBERADO'),
(6, 2, 'PLAQUETAS', 50, DATE_SUB(CURDATE(), INTERVAL 210 DAY), DATE_SUB(CURDATE(), INTERVAL 205 DAY), 'DESCARTADO'),

(7, 3, 'HEMACIAS', 260, DATE_SUB(CURDATE(), INTERVAL 95 DAY), DATE_SUB(CURDATE(), INTERVAL 53 DAY), 'LIBERADO'),
(8, 3, 'PLASMA', 180, DATE_SUB(CURDATE(), INTERVAL 95 DAY), DATE_ADD(CURDATE(), INTERVAL 270 DAY), 'DISPONIVEL'),
(9, 3, 'PLAQUETAS', 55, DATE_SUB(CURDATE(), INTERVAL 95 DAY), DATE_SUB(CURDATE(), INTERVAL 90 DAY), 'DESCARTADO'),

(10, 4, 'HEMACIAS', 255, DATE_SUB(CURDATE(), INTERVAL 100 DAY), DATE_SUB(CURDATE(), INTERVAL 58 DAY), 'LIBERADO'),
(11, 4, 'PLASMA', 175, DATE_SUB(CURDATE(), INTERVAL 100 DAY), DATE_ADD(CURDATE(), INTERVAL 265 DAY), 'DISPONIVEL'),
(12, 4, 'PLAQUETAS', 50, DATE_SUB(CURDATE(), INTERVAL 100 DAY), DATE_SUB(CURDATE(), INTERVAL 95 DAY), 'LIBERADO'),

(13, 5, 'HEMACIAS', 270, DATE_SUB(CURDATE(), INTERVAL 70 DAY), DATE_SUB(CURDATE(), INTERVAL 28 DAY), 'LIBERADO'),
(14, 5, 'PLASMA', 185, DATE_SUB(CURDATE(), INTERVAL 70 DAY), DATE_ADD(CURDATE(), INTERVAL 295 DAY), 'DISPONIVEL'),
(15, 5, 'PLAQUETAS', 55, DATE_SUB(CURDATE(), INTERVAL 70 DAY), DATE_SUB(CURDATE(), INTERVAL 65 DAY), 'DESCARTADO'),

(16, 6, 'HEMACIAS', 250, DATE_SUB(CURDATE(), INTERVAL 50 DAY), DATE_SUB(CURDATE(), INTERVAL 8 DAY), 'DESCARTADO'),
(17, 6, 'PLASMA', 170, DATE_SUB(CURDATE(), INTERVAL 50 DAY), DATE_ADD(CURDATE(), INTERVAL 315 DAY), 'LIBERADO'),
(18, 6, 'PLAQUETAS', 50, DATE_SUB(CURDATE(), INTERVAL 50 DAY), DATE_SUB(CURDATE(), INTERVAL 45 DAY), 'DESCARTADO'),

(19, 7, 'HEMACIAS', 260, DATE_SUB(CURDATE(), INTERVAL 35 DAY), DATE_ADD(CURDATE(), INTERVAL 6 DAY), 'DISPONIVEL'),
(20, 7, 'PLASMA', 180, DATE_SUB(CURDATE(), INTERVAL 35 DAY), DATE_ADD(CURDATE(), INTERVAL 330 DAY), 'DISPONIVEL'),
(21, 7, 'PLAQUETAS', 55, DATE_SUB(CURDATE(), INTERVAL 35 DAY), DATE_SUB(CURDATE(), INTERVAL 30 DAY), 'DESCARTADO'),

(22, 8, 'HEMACIAS', 265, DATE_SUB(CURDATE(), INTERVAL 25 DAY), DATE_ADD(CURDATE(), INTERVAL 17 DAY), 'LIBERADO'),
(23, 8, 'PLASMA', 180, DATE_SUB(CURDATE(), INTERVAL 25 DAY), DATE_ADD(CURDATE(), INTERVAL 340 DAY), 'DISPONIVEL'),
(24, 8, 'PLAQUETAS', 55, DATE_SUB(CURDATE(), INTERVAL 25 DAY), DATE_SUB(CURDATE(), INTERVAL 20 DAY), 'LIBERADO'),

(25, 9, 'HEMACIAS', 255, DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 22 DAY), 'DISPONIVEL'),
(26, 9, 'PLASMA', 175, DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 345 DAY), 'DISPONIVEL'),
(27, 9, 'PLAQUETAS', 55, DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_ADD(CURDATE(), INTERVAL 3 DAY), 'DISPONIVEL'),

(28, 10, 'HEMACIAS', 260, DATE_SUB(CURDATE(), INTERVAL 15 DAY), DATE_ADD(CURDATE(), INTERVAL 4 DAY), 'DISPONIVEL'),
(29, 10, 'PLASMA', 180, DATE_SUB(CURDATE(), INTERVAL 15 DAY), DATE_ADD(CURDATE(), INTERVAL 350 DAY), 'QUARENTENA'),
(30, 10, 'PLAQUETAS', 50, DATE_SUB(CURDATE(), INTERVAL 15 DAY), DATE_ADD(CURDATE(), INTERVAL 2 DAY), 'DISPONIVEL');

-- 10. Subclasses da especializacao total e exclusiva (10 + 10 + 10 = 30 registros)
INSERT INTO concentrado_hemacias (id_hemocomponente, hematocrito_pct, solucao_conservante, temp_armazenamento) VALUES
(1, 64.5, 'SAGM', '2C a 6C'),
(4, 62.0, 'SAGM', '2C a 6C'),
(7, 65.0, 'SAGM', '2C a 6C'),
(10, 62.5, 'SAGM', '2C a 6C'),
(13, 68.0, 'CPDA-1', '2C a 6C'),
(16, 61.0, 'SAGM', '2C a 6C'),
(19, 66.5, 'SAGM', '2C a 6C'),
(22, 64.0, 'SAGM', '2C a 6C'),
(25, 63.0, 'CPDA-1', '2C a 6C'),
(28, 67.0, 'SAGM', '2C a 6C');

INSERT INTO plasma (id_hemocomponente, congelamento_horas, temp_armazenamento) VALUES
(2, 6, '-20C ou inferior'),
(5, 7, '-20C ou inferior'),
(8, 6, '-20C ou inferior'),
(11, 8, '-20C ou inferior'),
(14, 5, '-20C ou inferior'),
(17, 7, '-20C ou inferior'),
(20, 6, '-20C ou inferior'),
(23, 6, '-20C ou inferior'),
(26, 4, '-20C ou inferior'),
(29, 9, '-20C ou inferior');

INSERT INTO plaquetas (id_hemocomponente, contagem_plaquetas, agitacao_continua, temp_armazenamento) VALUES
(3, '5.6 x 10^10', 1, '20C a 24C'),
(6, '5.9 x 10^10', 1, '20C a 24C'),
(9, '5.5 x 10^10', 1, '20C a 24C'),
(12, '6.0 x 10^10', 1, '20C a 24C'),
(15, '5.8 x 10^10', 1, '20C a 24C'),
(18, '6.1 x 10^10', 1, '20C a 24C'),
(21, '5.7 x 10^10', 1, '20C a 24C'),
(24, '6.2 x 10^10', 1, '20C a 24C'),
(27, '5.9 x 10^10', 1, '20C a 24C'),
(30, '6.0 x 10^10', 1, '20C a 24C');

-- 11. Exames sorologicos e imuno-hematologicos (10 registros)
INSERT INTO exame_sorologico (id_exame, nome_exame, descricao) VALUES
(1, 'HIV I/II', 'Pesquisa de anticorpos e antigeno p24 para HIV'),
(2, 'Hepatite B - HBsAg', 'Deteccao do antigeno de superficie da Hepatite B'),
(3, 'Hepatite B - Anti-HBc', 'Pesquisa de anticorpos contra o core do HBV'),
(4, 'Hepatite C - Anti-HCV', 'Pesquisa de anticorpos contra o virus da Hepatite C'),
(5, 'Sifilis - VDRL', 'Triagem sorologica para Treponema pallidum'),
(6, 'Doenca de Chagas', 'Pesquisa de anticorpos anti-Trypanosoma cruzi'),
(7, 'HTLV I/II', 'Pesquisa de anticorpos para virus linfotropico humano'),
(8, 'Teste NAT HIV/HCV/HBV', 'Deteccao molecular de acidos nucleicos virais'),
(9, 'Tipagem ABO/Rh', 'Confirmacao direta e reversa do grupo sanguineo'),
(10, 'Pesquisa Anticorpos Irregulares', 'Triagem de anticorpos antieritrocitarios irregulares');

-- 12. Resultados de exames (24 registros na tabela associativa)
INSERT INTO resultado_exame (id_resultado_exame, id_bolsa, id_exame, data_exame, resultado, lote_reagente, responsavel_tecnico) VALUES
(1, 1, 1, DATE_SUB(NOW(), INTERVAL 179 DAY), 'NAO_REAGENTE', 'LOT-HIV-090', 'Bioq. Andreza Souza'),
(2, 2, 1, DATE_SUB(NOW(), INTERVAL 209 DAY), 'NAO_REAGENTE', 'LOT-HIV-088', 'Bioq. Andreza Souza'),
(3, 3, 1, DATE_SUB(NOW(), INTERVAL 94 DAY), 'NAO_REAGENTE', 'LOT-HIV-101', 'Bioq. Andreza Souza'),
(4, 3, 2, DATE_SUB(NOW(), INTERVAL 94 DAY), 'NAO_REAGENTE', 'LOT-HBV-102', 'Bioq. Andreza Souza'),
(5, 4, 1, DATE_SUB(NOW(), INTERVAL 99 DAY), 'NAO_REAGENTE', 'LOT-HIV-101', 'Bioq. Marcos Vieira'),
(6, 4, 4, DATE_SUB(NOW(), INTERVAL 99 DAY), 'NAO_REAGENTE', 'LOT-HCV-104', 'Bioq. Marcos Vieira'),
(7, 5, 1, DATE_SUB(NOW(), INTERVAL 69 DAY), 'NAO_REAGENTE', 'LOT-HIV-105', 'Bioq. Andreza Souza'),
(8, 5, 5, DATE_SUB(NOW(), INTERVAL 69 DAY), 'NAO_REAGENTE', 'LOT-VDR-106', 'Bioq. Andreza Souza'),
(9, 6, 1, DATE_SUB(NOW(), INTERVAL 49 DAY), 'NAO_REAGENTE', 'LOT-HIV-105', 'Bioq. Marcos Vieira'),
(10, 6, 6, DATE_SUB(NOW(), INTERVAL 49 DAY), 'NAO_REAGENTE', 'LOT-CHG-107', 'Bioq. Marcos Vieira'),
(11, 7, 1, DATE_SUB(NOW(), INTERVAL 34 DAY), 'NAO_REAGENTE', 'LOT-HIV-108', 'Bioq. Andreza Souza'),
(12, 7, 8, DATE_SUB(NOW(), INTERVAL 34 DAY), 'NAO_REAGENTE', 'LOT-NAT-110', 'Bioq. Andreza Souza'),
(13, 8, 1, DATE_SUB(NOW(), INTERVAL 24 DAY), 'NAO_REAGENTE', 'LOT-HIV-108', 'Bioq. Marcos Vieira'),
(14, 8, 7, DATE_SUB(NOW(), INTERVAL 24 DAY), 'NAO_REAGENTE', 'LOT-HTL-111', 'Bioq. Marcos Vieira'),
(15, 9, 1, DATE_SUB(NOW(), INTERVAL 19 DAY), 'NAO_REAGENTE', 'LOT-HIV-112', 'Bioq. Andreza Souza'),
(16, 9, 9, DATE_SUB(NOW(), INTERVAL 19 DAY), 'NAO_REAGENTE', 'LOT-ABO-113', 'Bioq. Andreza Souza'),
(17, 10, 1, DATE_SUB(NOW(), INTERVAL 14 DAY), 'NAO_REAGENTE', 'LOT-HIV-112', 'Bioq. Marcos Vieira'),
(18, 10, 9, DATE_SUB(NOW(), INTERVAL 14 DAY), 'NAO_REAGENTE', 'LOT-ABO-113', 'Bioq. Marcos Vieira'),
(19, 10, 10, DATE_SUB(NOW(), INTERVAL 14 DAY), 'INCONCLUSIVO', 'LOT-PAI-114', 'Bioq. Marcos Vieira'),
(20, 11, 1, DATE_SUB(NOW(), INTERVAL 9 DAY), 'NAO_REAGENTE', 'LOT-HIV-112', 'Bioq. Andreza Souza'),
(21, 11, 2, DATE_SUB(NOW(), INTERVAL 9 DAY), 'REAGENTE', 'LOT-HBV-115', 'Bioq. Andreza Souza'),
(22, 11, 3, DATE_SUB(NOW(), INTERVAL 9 DAY), 'REAGENTE', 'LOT-HBC-116', 'Bioq. Andreza Souza'),
(23, 12, 1, DATE_SUB(NOW(), INTERVAL 7 DAY), 'NAO_REAGENTE', 'LOT-HIV-117', 'Bioq. Marcos Vieira'),
(24, 13, 8, DATE_SUB(NOW(), INTERVAL 1 DAY), 'NAO_REAGENTE', 'LOT-NAT-118', 'Bioq. Marcos Vieira');

-- 13. Hospitais conveniados (10 registros: hospitais 9 e 10 ainda sem requisicoes)
INSERT INTO hospital (id_hospital, nome, cnpj, cidade, telefone, conveniado) VALUES
(1, 'Santa Casa de Piracicaba', '54389123000101', 'Piracicaba', '1934175000', 1),
(2, 'Hospital dos Fornecedores de Cana', '54389123000102', 'Piracicaba', '1934032800', 1),
(3, 'Hospital Regional de Piracicaba', '54389123000103', 'Piracicaba', '1934129000', 1),
(4, 'Hospital Municipal Dr. Waldemar Tebaldi', '54389123000104', 'Americana', '1934716700', 1),
(5, 'Santa Casa de Limeira', '54389123000105', 'Limeira', '1934466100', 1),
(6, 'Hospital Sao Francisco de Americana', '54389123000106', 'Americana', '1934758000', 1),
(7, 'Santa Casa de Rio Claro', '54389123000107', 'Rio Claro', '1935357000', 1),
(8, 'Hospital Unimed Piracicaba', '54389123000108', 'Piracicaba', '1934376000', 1),
(9, 'Hospital Beneficencia Portuguesa', '54389123000109', 'Campinas', '1937391000', 1),
(10, 'Pronto Socorro Municipal de Capivari', '54389123000110', 'Capivari', '1934912000', 0);

-- 14. Requisicoes hospitalares (12 registros, com pedidos no trimestre atual e em aberto)
INSERT INTO requisicao (id_requisicao, id_hospital, data_requisicao, prioridade, status) VALUES
(1, 1, DATE_SUB(NOW(), INTERVAL 170 DAY), 'ROTINA', 'ATENDIDA'),
(2, 2, DATE_SUB(NOW(), INTERVAL 150 DAY), 'URGENTE', 'ATENDIDA'),
(3, 1, DATE_SUB(NOW(), INTERVAL 80 DAY), 'EMERGENCIA', 'ATENDIDA'),
(4, 3, DATE_SUB(NOW(), INTERVAL 65 DAY), 'URGENTE', 'ATENDIDA_PARCIAL'),
(5, 1, DATE_SUB(NOW(), INTERVAL 60 DAY), 'ROTINA', 'ATENDIDA'),
(6, 4, DATE_SUB(NOW(), INTERVAL 40 DAY), 'URGENTE', 'ATENDIDA'),
(7, 2, DATE_SUB(NOW(), INTERVAL 30 DAY), 'EMERGENCIA', 'ATENDIDA'),
(8, 5, DATE_SUB(NOW(), INTERVAL 22 DAY), 'ROTINA', 'ABERTA'),
(9, 1, DATE_SUB(NOW(), INTERVAL 12 DAY), 'URGENTE', 'ABERTA'),
(10, 6, DATE_SUB(NOW(), INTERVAL 8 DAY), 'ROTINA', 'ABERTA'),
(11, 7, DATE_SUB(NOW(), INTERVAL 4 DAY), 'EMERGENCIA', 'ABERTA'),
(12, 8, DATE_SUB(NOW(), INTERVAL 1 DAY), 'ROTINA', 'CANCELADA');

-- 15. Itens das requisicoes (21 registros na entidade fraca)
INSERT INTO item_requisicao (id_requisicao, numero_item, tipo_componente, tipo_sanguineo, quantidade_solicitada) VALUES
(1, 1, 'HEMACIAS', 'O+', 1),
(1, 2, 'PLASMA', 'O+', 1),
(2, 1, 'PLASMA', 'A+', 1),
(2, 2, 'HEMACIAS', 'A+', 1),
(2, 3, 'PLAQUETAS', 'A+', 1),
(3, 1, 'HEMACIAS', 'O-', 1),
(4, 1, 'PLASMA', 'B+', 1),
(4, 2, 'PLAQUETAS', 'B+', 1),
(5, 1, 'HEMACIAS', 'AB+', 1),
(6, 1, 'PLAQUETAS', 'AB+', 1),
(7, 1, 'HEMACIAS', 'AB+', 1),
(8, 1, 'HEMACIAS', 'A-', 2),
(8, 2, 'PLASMA', 'A-', 1),
(9, 1, 'HEMACIAS', 'O+', 1),
(9, 2, 'PLAQUETAS', 'O+', 1),
(10, 1, 'HEMACIAS', 'A+', 2),
(10, 2, 'PLASMA', 'A+', 1),
(11, 1, 'HEMACIAS', 'O-', 3),
(11, 2, 'PLAQUETAS', 'O-', 1),
(12, 1, 'PLASMA', 'B-', 1),
(12, 2, 'HEMACIAS', 'B-', 1);

-- 16. Liberacoes (10 registros correspondentes aos 10 hemocomponentes com status LIBERADO)
INSERT INTO liberacao (id_liberacao, id_requisicao, id_hemocomponente, data_liberacao, responsavel_liberacao) VALUES
(1, 1, 1, DATE_SUB(NOW(), INTERVAL 165 DAY), 'Biom. Renato Teixeira'),
(2, 1, 2, DATE_SUB(NOW(), INTERVAL 165 DAY), 'Biom. Renato Teixeira'),
(3, 2, 5, DATE_SUB(NOW(), INTERVAL 145 DAY), 'Biom. Renato Teixeira'),
(4, 2, 10, DATE_SUB(NOW(), INTERVAL 95 DAY), 'Biom. Larissa Prado'),
(5, 2, 12, DATE_SUB(NOW(), INTERVAL 97 DAY), 'Biom. Larissa Prado'),
(6, 3, 13, DATE_SUB(NOW(), INTERVAL 68 DAY), 'Biom. Larissa Prado'),
(7, 4, 17, DATE_SUB(NOW(), INTERVAL 48 DAY), 'Biom. Renato Teixeira'),
(8, 5, 7, DATE_SUB(NOW(), INTERVAL 55 DAY), 'Biom. Larissa Prado'),
(9, 6, 24, DATE_SUB(NOW(), INTERVAL 22 DAY), 'Biom. Renato Teixeira'),
(10, 7, 22, DATE_SUB(NOW(), INTERVAL 24 DAY), 'Biom. Larissa Prado');

-- 17. Descartes (10 registros: 2 bolsas descartadas + 8 hemocomponentes expirados)
INSERT INTO descarte (id_descarte, id_bolsa, id_hemocomponente, id_resultado_exame_motivo, data_descarte, motivo_descarte, observacao) VALUES
(1, 11, NULL, 21, DATE_SUB(NOW(), INTERVAL 9 DAY), 'SOROLOGIA_REAGENTE', 'Bolsa descartada por HBsAg e Anti-HBc reagentes'),
(2, 12, NULL, NULL, DATE_SUB(NOW(), INTERVAL 7 DAY), 'AVARIA_BOLSA', 'Ruptura de selo durante centrifugacao'),
(3, NULL, 3, NULL, DATE_SUB(NOW(), INTERVAL 174 DAY), 'VALIDADE_VENCIDA', 'Plaquetas expiradas apos 5 dias'),
(4, NULL, 4, NULL, DATE_SUB(NOW(), INTERVAL 167 DAY), 'VALIDADE_VENCIDA', 'Concentrado de hemacias vencido sem uso'),
(5, NULL, 6, NULL, DATE_SUB(NOW(), INTERVAL 204 DAY), 'VALIDADE_VENCIDA', 'Plaquetas expiradas apos 5 dias'),
(6, NULL, 9, NULL, DATE_SUB(NOW(), INTERVAL 89 DAY), 'VALIDADE_VENCIDA', 'Plaquetas expiradas apos 5 dias'),
(7, NULL, 15, NULL, DATE_SUB(NOW(), INTERVAL 64 DAY), 'VALIDADE_VENCIDA', 'Plaquetas expiradas sem requisicao'),
(8, NULL, 16, NULL, DATE_SUB(NOW(), INTERVAL 7 DAY), 'VALIDADE_VENCIDA', 'Concentrado de hemacias vencido em estoque'),
(9, NULL, 18, NULL, DATE_SUB(NOW(), INTERVAL 44 DAY), 'VALIDADE_VENCIDA', 'Plaquetas expiradas apos 5 dias'),
(10, NULL, 21, NULL, DATE_SUB(NOW(), INTERVAL 29 DAY), 'VALIDADE_VENCIDA', 'Plaquetas expiradas apos 5 dias');

SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
