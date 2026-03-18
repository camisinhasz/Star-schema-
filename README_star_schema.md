# Star Schema — Análise de Docência Universitária

Projeto desenvolvido como desafio da DIO (Formação Power BI Analyst), implementando o modelo dimensional Star Schema com foco no objeto de análise **Professor**.

---

## Contexto

O modelo tem como objetivo permitir análises sobre a atuação docente: quais disciplinas cada professor ministra, em quais cursos e departamentos, com que carga horária, ao longo do tempo.

---

## Estrutura do modelo estrela

### Tabela Fato

**Fato_Docencia** — cada linha representa a oferta de uma disciplina por um professor em um determinado semestre letivo.

| Coluna | Tipo | Descrição |
|---|---|---|
| sk_professor | FK | Dimensão Professor |
| sk_disciplina | FK | Dimensão Disciplina |
| sk_departamento | FK | Dimensão Departamento |
| sk_curso | FK | Dimensão Curso |
| sk_data | FK | Dimensão Data |
| qtd_horas_aula | DECIMAL | Horas ministradas no semestre |
| qtd_turmas | INT | Número de turmas da disciplina |
| qtd_alunos_turma | INT | Média de alunos por turma |
| ind_coordenador | BOOLEAN | Professor é coordenador do curso? |

### Dimensões

**Dim_Professor** — atributos do professor com suporte a SCD Tipo 2 (histórico de mudanças).

**Dim_Disciplina** — informações da disciplina: carga horária, créditos, tipo (obrigatória/eletiva) e modalidade.

**Dim_Departamento** — departamento ao qual o professor é vinculado, incluindo campus e centro de ensino.

**Dim_Curso** — curso em que a disciplina é ofertada, com nível (graduação/pós), turno e duração.

**Dim_Data** — granularidade em semestre letivo. Campos derivados: período letivo (ex: 2024.1), indicador de férias, datas de início e fim do semestre.

---

## Decisões de modelagem

**Por que a granularidade da fato é semestre letivo?**
O evento natural de análise docente é a oferta por semestre: um professor ministra uma disciplina para um curso em um semestre. Granularidades menores (por aula) aumentariam o volume sem agregar valor analítico para os indicadores propostos.

**Por que Dim_Data inclui campos de semestre e período letivo?**
O modelo relacional original não possui datas explícitas. A dimensão Data foi criada para compensar essa ausência, com granularidade adequada ao contexto acadêmico. Campos como `periodo_letivo` (2024.1) e `ano_semestre` (202401) facilitam filtros e agrupamentos no Power BI sem necessidade de cálculos adicionais.

**Por que SCD Tipo 2 em Dim_Professor?**
Atributos como titulação e regime de trabalho mudam ao longo da carreira. O SCD Tipo 2 preserva o histórico, permitindo análises como "qual era a titulação do professor quando ministrou este curso em 2020".

---

## Queries analíticas implementadas

- Total de horas por professor por semestre
- Carga horária média por titulação
- Disciplinas mais ministradas por departamento
- Professores coordenadores por curso e período
- Evolução da carga horária por professor ano a ano

---

## Arquivos

| Arquivo | Descrição |
|---|---|
| `star_schema_professor.sql` | DDL + dados + queries analíticas |
| `README.md` | Este documento |

---

## Tecnologias

- MySQL 8+
- SQL (DDL, DML)
- Modelagem dimensional (Star Schema)
- Power BI Desktop (consumo do modelo)
