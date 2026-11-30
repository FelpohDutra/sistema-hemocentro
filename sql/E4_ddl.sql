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
