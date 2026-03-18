-- ============================================================
-- STAR SCHEMA — Análise de Docência
-- Objeto de análise: Professor
-- Autor: camisinhasz
-- ============================================================

CREATE DATABASE IF NOT EXISTS dw_universidade;
USE dw_universidade;

-- ============================================================
-- DIMENSÕES
-- ============================================================

CREATE TABLE Dim_Professor (
    sk_professor       INT          NOT NULL AUTO_INCREMENT,
    id_professor       INT          NOT NULL,
    nome_completo      VARCHAR(100) NOT NULL,
    titulacao          ENUM('Graduacao','Especializacao','Mestrado','Doutorado','Pos-Doutorado') NOT NULL,
    regime_trabalho    ENUM('20h','40h','DE') NOT NULL,
    especialidade      VARCHAR(100),
    status_ativo       BOOLEAN      NOT NULL DEFAULT TRUE,
    -- SCD Type 2
    dt_inicio_vigencia DATE         NOT NULL,
    dt_fim_vigencia    DATE,
    ind_registro_atual BOOLEAN      NOT NULL DEFAULT TRUE,
    PRIMARY KEY (sk_professor)
);

CREATE TABLE Dim_Disciplina (
    sk_disciplina      INT          NOT NULL AUTO_INCREMENT,
    id_disciplina      INT          NOT NULL,
    nome_disciplina    VARCHAR(100) NOT NULL,
    carga_horaria      INT          NOT NULL,
    creditos           INT          NOT NULL,
    tipo               ENUM('Obrigatoria','Eletiva','Optativa') NOT NULL,
    area_conhecimento  VARCHAR(80),
    modalidade         ENUM('Presencial','EAD','Hibrida') NOT NULL DEFAULT 'Presencial',
    PRIMARY KEY (sk_disciplina)
);

CREATE TABLE Dim_Departamento (
    sk_departamento    INT          NOT NULL AUTO_INCREMENT,
    id_departamento    INT          NOT NULL,
    nome_departamento  VARCHAR(100) NOT NULL,
    sigla              VARCHAR(10)  NOT NULL,
    campus             VARCHAR(80)  NOT NULL,
    centro_ensino      VARCHAR(100),
    nome_chefe_depto   VARCHAR(100),
    PRIMARY KEY (sk_departamento)
);

CREATE TABLE Dim_Curso (
    sk_curso           INT          NOT NULL AUTO_INCREMENT,
    id_curso           INT          NOT NULL,
    nome_curso         VARCHAR(100) NOT NULL,
    nivel              ENUM('Graduacao','Pos-Graduacao Lato','Pos-Graduacao Stricto','Tecnologo') NOT NULL,
    modalidade         ENUM('Presencial','EAD','Hibrida') NOT NULL,
    turno              ENUM('Matutino','Vespertino','Noturno','Integral') NOT NULL,
    duracao_semestres  INT          NOT NULL,
    PRIMARY KEY (sk_curso)
);

-- Dimensão de Datas (granularidade: semestre letivo)
CREATE TABLE Dim_Data (
    sk_data            INT          NOT NULL AUTO_INCREMENT,
    data_completa      DATE         NOT NULL,
    dia                INT          NOT NULL,
    mes                INT          NOT NULL,
    nome_mes           VARCHAR(15)  NOT NULL,
    trimestre          INT          NOT NULL,
    semestre           INT          NOT NULL,         -- 1 ou 2
    ano                INT          NOT NULL,
    periodo_letivo     VARCHAR(10)  NOT NULL,         -- ex: '2024.1'
    ano_semestre       CHAR(6)      NOT NULL,         -- ex: '202401'
    ind_ferias         BOOLEAN      NOT NULL DEFAULT FALSE,
    dt_inicio_semestre DATE         NOT NULL,
    dt_fim_semestre    DATE         NOT NULL,
    PRIMARY KEY (sk_data)
);

-- ============================================================
-- TABELA FATO
-- ============================================================

CREATE TABLE Fato_Docencia (
    sk_fato            INT            NOT NULL AUTO_INCREMENT,
    sk_professor       INT            NOT NULL,
    sk_disciplina      INT            NOT NULL,
    sk_departamento    INT            NOT NULL,
    sk_curso           INT            NOT NULL,
    sk_data            INT            NOT NULL,
    -- medidas
    qtd_horas_aula     DECIMAL(6,1)   NOT NULL DEFAULT 0,
    qtd_turmas         INT            NOT NULL DEFAULT 0,
    qtd_alunos_turma   INT            NOT NULL DEFAULT 0,
    ind_coordenador    BOOLEAN        NOT NULL DEFAULT FALSE,
    PRIMARY KEY (sk_fato),
    CONSTRAINT fk_fat_prof FOREIGN KEY (sk_professor)   REFERENCES Dim_Professor(sk_professor),
    CONSTRAINT fk_fat_disc FOREIGN KEY (sk_disciplina)  REFERENCES Dim_Disciplina(sk_disciplina),
    CONSTRAINT fk_fat_dept FOREIGN KEY (sk_departamento)REFERENCES Dim_Departamento(sk_departamento),
    CONSTRAINT fk_fat_curs FOREIGN KEY (sk_curso)       REFERENCES Dim_Curso(sk_curso),
    CONSTRAINT fk_fat_data FOREIGN KEY (sk_data)        REFERENCES Dim_Data(sk_data)
);

-- ============================================================
-- DADOS DE EXEMPLO
-- ============================================================

INSERT INTO Dim_Professor (id_professor,nome_completo,titulacao,regime_trabalho,especialidade,status_ativo,dt_inicio_vigencia,ind_registro_atual) VALUES
(1,'Carlos Andrade',    'Doutorado',   'DE',  'Banco de Dados',       TRUE,'2020-01-01',TRUE),
(2,'Fernanda Lima',     'Mestrado',    '40h', 'Engenharia de Software',TRUE,'2019-03-01',TRUE),
(3,'Roberto Nunes',     'Doutorado',   'DE',  'Redes de Computadores', TRUE,'2021-06-01',TRUE),
(4,'Ana Paula Souza',   'Pos-Doutorado','DE', 'Inteligencia Artificial',TRUE,'2018-02-01',TRUE),
(5,'Marcos Teixeira',   'Mestrado',    '20h', 'Sistemas Operacionais', TRUE,'2022-08-01',TRUE);

INSERT INTO Dim_Disciplina (id_disciplina,nome_disciplina,carga_horaria,creditos,tipo,area_conhecimento,modalidade) VALUES
(101,'Banco de Dados',          60, 4,'Obrigatoria','Computacao','Presencial'),
(102,'Eng. de Software',        60, 4,'Obrigatoria','Computacao','Presencial'),
(103,'Redes de Computadores',   60, 4,'Obrigatoria','Computacao','Presencial'),
(104,'Inteligencia Artificial', 60, 4,'Eletiva',    'Computacao','Presencial'),
(105,'Sistemas Operacionais',   60, 4,'Obrigatoria','Computacao','Presencial'),
(106,'Estrutura de Dados',      60, 4,'Obrigatoria','Computacao','Hibrida');

INSERT INTO Dim_Departamento (id_departamento,nome_departamento,sigla,campus,centro_ensino,nome_chefe_depto) VALUES
(1,'Departamento de Computacao',  'DCC', 'Campus Central','Centro de Tecnologia',   'Prof. Dr. João Mendes'),
(2,'Departamento de Matematica',  'DMA', 'Campus Central','Centro de Ciencias Exatas','Profa. Dra. Maria Faria'),
(3,'Departamento de Engenharia',  'DEG', 'Campus Norte',  'Centro de Engenharia',   'Prof. Dr. Paulo Braga');

INSERT INTO Dim_Curso (id_curso,nome_curso,nivel,modalidade,turno,duracao_semestres) VALUES
(1,'Ciencia da Computacao','Graduacao',   'Presencial','Integral',8),
(2,'Sistemas de Informacao','Graduacao',  'Presencial','Noturno', 8),
(3,'Eng. de Software',     'Graduacao',   'Hibrida',   'Integral',8),
(4,'IA e Machine Learning','Pos-Graduacao Stricto','Presencial','Integral',4);

INSERT INTO Dim_Data (data_completa,dia,mes,nome_mes,trimestre,semestre,ano,periodo_letivo,ano_semestre,ind_ferias,dt_inicio_semestre,dt_fim_semestre) VALUES
('2024-03-01',1,3,'Marco',   1,1,2024,'2024.1','202401',FALSE,'2024-03-01','2024-07-15'),
('2024-08-01',1,8,'Agosto',  3,2,2024,'2024.2','202402',FALSE,'2024-08-01','2024-12-15'),
('2023-03-01',1,3,'Marco',   1,1,2023,'2023.1','202301',FALSE,'2023-03-01','2023-07-15'),
('2023-08-01',1,8,'Agosto',  3,2,2023,'2023.2','202302',FALSE,'2023-08-01','2023-12-15');

INSERT INTO Fato_Docencia (sk_professor,sk_disciplina,sk_departamento,sk_curso,sk_data,qtd_horas_aula,qtd_turmas,qtd_alunos_turma,ind_coordenador) VALUES
(1,101,1,1,1,60,2,35,FALSE),
(1,101,1,2,1,60,1,40,FALSE),
(2,102,1,1,1,60,2,38,TRUE),
(3,103,1,1,2,60,2,32,FALSE),
(4,104,1,4,1,60,1,20,TRUE),
(5,105,1,2,2,60,3,42,FALSE),
(1,101,1,1,3,60,2,33,FALSE),
(2,102,1,3,3,60,2,36,TRUE),
(4,104,1,4,4,60,1,18,TRUE),
(3,106,1,2,4,60,2,29,FALSE);

-- ============================================================
-- QUERIES ANALÍTICAS
-- ============================================================

-- Q1: Total de horas por professor por semestre
SELECT
    p.nome_completo,
    d.periodo_letivo,
    SUM(f.qtd_horas_aula)            AS total_horas,
    SUM(f.qtd_turmas)                AS total_turmas,
    SUM(f.qtd_turmas * f.qtd_alunos_turma) AS total_alunos
FROM Fato_Docencia f
JOIN Dim_Professor   p ON f.sk_professor   = p.sk_professor
JOIN Dim_Data        d ON f.sk_data        = d.sk_data
GROUP BY p.nome_completo, d.periodo_letivo
ORDER BY d.periodo_letivo, total_horas DESC;

-- Q2: Carga horária média por titulação
SELECT
    p.titulacao,
    COUNT(DISTINCT p.sk_professor)   AS qtd_professores,
    ROUND(AVG(f.qtd_horas_aula),1)   AS media_horas_semestre,
    SUM(f.qtd_turmas)                AS total_turmas
FROM Fato_Docencia f
JOIN Dim_Professor p ON f.sk_professor = p.sk_professor
GROUP BY p.titulacao
ORDER BY media_horas_semestre DESC;

-- Q3: Disciplinas mais ministradas por departamento
SELECT
    dp.nome_departamento,
    di.nome_disciplina,
    COUNT(f.sk_fato)                 AS vezes_ofertada,
    SUM(f.qtd_alunos_turma)          AS total_alunos
FROM Fato_Docencia f
JOIN Dim_Departamento dp ON f.sk_departamento = dp.sk_departamento
JOIN Dim_Disciplina   di ON f.sk_disciplina   = di.sk_disciplina
GROUP BY dp.nome_departamento, di.nome_disciplina
ORDER BY vezes_ofertada DESC;

-- Q4: Professores coordenadores por curso
SELECT
    c.nome_curso,
    p.nome_completo,
    d.periodo_letivo
FROM Fato_Docencia f
JOIN Dim_Professor p ON f.sk_professor = p.sk_professor
JOIN Dim_Curso     c ON f.sk_curso     = c.sk_curso
JOIN Dim_Data      d ON f.sk_data      = d.sk_data
WHERE f.ind_coordenador = TRUE
ORDER BY d.periodo_letivo, c.nome_curso;

-- Q5: Evolução de carga horária por professor (ano a ano)
SELECT
    p.nome_completo,
    d.ano,
    SUM(f.qtd_horas_aula) AS total_horas_ano
FROM Fato_Docencia f
JOIN Dim_Professor p ON f.sk_professor = p.sk_professor
JOIN Dim_Data      d ON f.sk_data      = d.sk_data
GROUP BY p.nome_completo, d.ano
ORDER BY p.nome_completo, d.ano;
