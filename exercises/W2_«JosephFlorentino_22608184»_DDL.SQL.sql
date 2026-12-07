CREATE SCHEMA Avaliacao2 --criação do schema avaliação
GO

CREATE TABLE Avaliacao2.Curso (
    codigoCurso     VARCHAR(10)     NOT NULL,
    nome            VARCHAR(255)    NOT NULL,
    grau            VARCHAR(25)    NOT NULL, --licenciatura, mestrado.
    CONSTRAINT pk_curso PRIMARY KEY (codigoCurso)
);

CREATE TABLE Avaliacao2.Curriculum(
    codigoCurso     VARCHAR(10)     NOT NULL,
    CONSTRAINT pk_curriculum    PRIMARY KEY (codigoCurso)
);

ALTER TABLE Avaliacao2.Curriculum ADD
    CONSTRAINT fk_curriculum_curso FOREIGN KEY (codigoCurso) REFERENCES
    Avaliacao2.Curso(codigoCurso);

CREATE TABLE Avaliacao2.Disciplina(
    codigoDisciplina    VARCHAR(10)   NOT NULL,
    nome                VARCHAR(150)    NOT NULL,
    area                VARCHAR(100)    NOT NULL,   --> área científica
    CONSTRAINT pk_disciplina PRIMARY KEY (codigoDisciplina)
);

CREATE TABLE Avaliacao2.CurriculumDisciplina(
    codigoCurso         VARCHAR(10)     NOT NULL,
    codigoDisciplina    VARCHAR(10)     NOT NULL,
    anoCurricular       NUMERIC(1)     NOT NULL,
    semestre            NUMERIC(1)    NOT NULL,
    CONSTRAINT pk_curriculum_disciplina PRIMARY KEY (codigoCurso,codigoDisciplina)
);

ALTER TABLE Avaliacao2.CurriculumDisciplina ADD
    CONSTRAINT ch_cd_ano CHECK (anoCurricular BETWEEN 1 AND 6),
    CONSTRAINT ch_cd_semestre CHECK (semestre BETWEEN 1 AND 2);

ALTER TABLE Avaliacao2.CurriculumDisciplina ADD
    CONSTRAINT fk_cd_curriculum FOREIGN KEY (codigoCurso) REFERENCES Avaliacao2.Curriculum(codigoCurso),
    CONSTRAINT fk_cd_disciplina FOREIGN KEY (codigoDisciplina) REFERENCES Avaliacao2.Disciplina(codigoDisciplina);

CREATE TABLE Avaliacao2.Precedencia(
    codigoDisciplina    VARCHAR(10)    NOT NULL, --> disciplina que tem precedência
    codigoPrecedente    VARCHAR(10)   NOT NULL, --> disciplina precedente
    CONSTRAINT pk_precedencia PRIMARY KEY (codigoDisciplina, codigoPrecedente)
);

ALTER TABLE Avaliacao2.Precedencia ADD
    CONSTRAINT ch_prec_distintas CHECK (codigoDisciplina <> codigoPrecedente);

ALTER TABLE Avaliacao2.Precedencia ADD
    CONSTRAINT fk_prec_disciplina FOREIGN KEY (codigoDisciplina) REFERENCES Avaliacao2.Disciplina(codigoDisciplina),
    CONSTRAINT fk_prec_precedente FOREIGN KEY (codigoPrecedente) REFERENCES Avaliacao2.Disciplina(codigoDisciplina);

CREATE TABLE Avaliacao2.Momento(
    data            DATE          NOT NULL,
    designacao      VARCHAR(100)    NOT NULL,
    CONSTRAINT pk_momento PRIMARY KEY (data,designacao)
);

CREATE TABLE Avaliacao2.MomentoDisciplina(
    data_              DATE            NOT NULL,
    designacao          VARCHAR(100)    NOT NULL,
    codigoDisciplina    VARCHAR(10)   NOT NULL,
    CONSTRAINT pk_momento_disciplina PRIMARY KEY (designacao,codigoDisciplina)
);

ALTER TABLE Avaliacao2.MomentoDisciplina ADD
    CONSTRAINT fk_md_momento FOREIGN KEY (designacao) REFERENCES Avaliacao2.Momento(designacao),
    CONSTRAINT fk_md_disciplina FOREIGN KEY (codigoDisciplina) REFERENCES Avaliacao2.Disciplina(codigoDisciplina);


CREATE TABLE Avaliacao2.Aluno(
    numeroAluno      NUMERIC(10)    NOT NULL,
    nome             VARCHAR(150)  NOT NULL,
    email            VARCHAR(150)    NOT NULL,
    dataNascimento   DATE           NOT NULL,
    codigoCurso      VARCHAR(10)     NOT NULL,
    CONSTRAINT pk_aluno PRIMARY KEY (numeroAluno)
);

ALTER TABLE Avaliacao2.Aluno ADD
    CONSTRAINT fk_aluno_curso FOREIGN KEY (codigoCurso) REFERENCES Avaliacao.Curso(codigoCurso);

CREATE TABLE Avaliacao2.Resultado(
    numeroAluno         NUMERIC(10)     NOT NULL,
    codigoDisciplina    VARCHAR(10)     NOT NULL,
    notaFinal           NUMERIC(7)    NULL,
    CONSTRAINT pk_resultado PRIMARY KEY (numeroAluno,codigoDisciplina)
);

ALTER TABLE Avaliacao2.Resultado ADD
    CONSTRAINT ch_resultado_nota CHECK (notaFinal BETWEEN 0 AND 20);

ALTER TABLE Avaliacao2.Resultado ADD
    CONSTRAINT fk_resultado_aluno FOREIGN KEY (numeroAluno) REFERENCES Avaliacao2.Aluno(numeroAluno),
    CONSTRAINT fk_resultado_disciplina FOREIGN KEY (codigoDisciplina) REFERENCES Avaliacao2.Disciplina(codigoDisciplina);

CREATE TABLE Avaliacao2.Avaliacao(
    numeroAluno         NUMERIC(10)     NOT NULL,
    codigoDisciplina    VARCHAR(10)     NOT NULL,
    data_               DATE            NOT NULL,
    designacao          VARCHAR(99)    NOT NULL,
    peso                NUMERIC(6)    NOT NULL,
    resultado           NUMERIC(5)    NULL,
    obrigatoria         NUMERIC(1)      NOT NULL,
    CONSTRAINT pk_avaliacao PRIMARY KEY (numeroAluno,codigoDisciplina,designacao)
);

ALTER TABLE Avaliacao2.Avaliacao ADD
    CONSTRAINT ch_avaliacao_peso CHECK (peso BETWEEN 0 AND 99),
    CONSTRAINT ch_avaliacao_resultado CHECK (resultado BETWEEN 0 AND 20), -- O aluno tem que estar inscrito na disciplina (Resultado)
    CONSTRAINT ch_avaliacao_obrigatoria CHECK (obrigatoria BETWEEN 0 AND 1);-- e o momento tem que existir na mesma disciplina (MomentoDisciplina)



ALTER TABLE Avaliacao2.Avaliacao ADD
    CONSTRAINT fk_avaliacao_resultado FOREIGN KEY (numeroAluno,codigoDisciplina) REFERENCES Avaliacao2.Resultado(numeroAluno,codigoDisciplina),
    CONSTRAINT fk_avaliacao_momento FOREIGN KEY (data,designacao,codigoDisciplina) REFERENCES Avaliacao2.MomentoDisciplina(designacao,codigoDisciplina);

CREATE TABLE Avaliacao2.RegraCalculo(
    idRegra                 NUMERIC(10)     NOT NULL,
    codigoDisciplina        VARCHAR(10)     NOT NULL,
    anoLetivo               VARCHAR(9)      NOT NULL,      
    descricao               VARCHAR(255)    NOT NULL,      
    notaMinimaAprovacao     NUMERIC(4)    NOT NULL,
    CONSTRAINT pk_regra_calculo PRIMARY KEY (idRegra)
);

ALTER TABLE Avaliacao2.RegraCalculo ADD
    CONSTRAINT ch_regra_notaminima CHECK (notaMinimaAprovacao BETWEEN 0 AND 20);

ALTER TABLE Avaliacao2.RegraCalculo ADD
    CONSTRAINT fk_regra_disciplina FOREIGN KEY (codigoDisciplina) REFERENCES Avaliacao2.Disciplina(codigoDisciplina);


-- Verificar se os objectos foram criados na BD:

SELECT * FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME = 'Avaliacao2';-- 1. SCHEMA

SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'Avaliacao2';-- 2. TABELA

SELECT * FROM INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = 'Avaliacao2';-- 3. Foreign Key

SELECT * FROM INFORMATION_SCHEMA.CHECK_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = 'Avaliacao2';-- 4. CHECK CONSTRAINT

SELECT * FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = 'Avaliacao2' AND CONSTRAINT_TYPE = 'PRIMARY KEY';-- 5. PRIMARY KEY
