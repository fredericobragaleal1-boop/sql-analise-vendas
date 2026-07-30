# Projeto SQL — Análise de Vendas e Indicadores Financeiros

Projeto de portfólio desenvolvido em MySQL para simular o trabalho de uma pessoa
analista de dados em uma empresa de comércio eletrônico.

O banco reúne clientes, produtos, pedidos, itens e pagamentos. As consultas
transformam esses dados em indicadores comerciais e financeiros úteis para a
tomada de decisão.

**Autor:** Frederico Leal  
**Tecnologia:** MySQL 8.0  
**Área:** SQL, análise de dados e inteligência de negócios

## Problema de negócio

A empresa fictícia **Vértice Commerce** precisa entender o desempenho das vendas
realizadas entre janeiro e junho de 2026. A gestão quer acompanhar faturamento,
lucro, ticket médio, comportamento dos clientes, produtos mais vendidos,
cancelamentos e evolução mensal.

Este projeto responde, entre outras, às seguintes perguntas:

1. Qual é o faturamento líquido de cada mês?
2. Qual é o ticket médio dos pedidos concluídos?
3. Quais produtos e categorias geram mais receita e lucro?
4. Quais clientes mais compram?
5. Qual é a taxa de cancelamento?
6. Como as vendas evoluem em relação ao mês anterior?
7. Quais produtos têm estoque baixo?
8. Qual é a participação de cada estado no faturamento?
9. Quais clientes podem ser classificados como VIP, recorrentes ou novos?
10. Quais produtos lideram as vendas dentro de cada categoria?

## Modelo de dados

```mermaid
erDiagram
    CLIENTES ||--o{ PEDIDOS : realiza
    PEDIDOS ||--|{ ITENS_PEDIDO : contem
    PRODUTOS ||--o{ ITENS_PEDIDO : aparece
    CATEGORIAS ||--o{ PRODUTOS : classifica
    PEDIDOS ||--|| PAGAMENTOS : recebe
```

| Tabela | Finalidade |
|---|---|
| `clientes` | Cadastro e localização dos clientes |
| `categorias` | Classificação dos produtos |
| `produtos` | Preço, custo, estoque e categoria |
| `pedidos` | Data, cliente e situação de cada pedido |
| `itens_pedido` | Produtos, quantidades e descontos |
| `pagamentos` | Forma, valor e situação do pagamento |

O banco contém 30 clientes, 6 categorias, 24 produtos, 60 pedidos, 120 itens de
pedido e 60 pagamentos fictícios. Nenhum dado pessoal real foi utilizado.

## Competências demonstradas

- Modelagem relacional e normalização;
- chaves primárias e estrangeiras;
- integridade de dados com `CHECK`, `UNIQUE` e índices;
- consultas com `SELECT`, `WHERE`, `ORDER BY` e `GROUP BY`;
- agregações com `SUM`, `AVG`, `COUNT`, `MIN` e `MAX`;
- relacionamentos com `INNER JOIN` e `LEFT JOIN`;
- lógica condicional com `CASE`;
- subconsultas e CTEs;
- funções de janela: `LAG`, `RANK`, `ROW_NUMBER` e soma acumulada;
- criação de views;
- análise de faturamento, lucro, ticket médio, retenção e crescimento;
- documentação técnica e interpretação de resultados.

## Estrutura do repositório

```text
sql-analise-vendas/
├── README.md
├── LICENSE
├── .gitignore
├── sql/
│   ├── 01_criacao_banco.sql
│   ├── 02_insercao_dados.sql
│   ├── 03_consultas_basicas.sql
│   ├── 04_analises_negocio.sql
│   ├── 05_consultas_avancadas.sql
│   ├── 06_views.sql
│   └── 07_validacoes.sql
├── docs/
│   ├── DICIONARIO_DE_DADOS.md
│   ├── RESULTADOS.md
│   ├── DESAFIOS_PARA_PRATICAR.md
│   └── GUIA_GITHUB.md
└── imagens/
    └── LEIA-ME.md
```

## Como executar

### 1. Instale as ferramentas

Instale o **MySQL Server 8.0** e o **MySQL Workbench**. Uma extensão instalada
no VS Code não substitui o servidor do banco de dados.

- [MySQL Installer para Windows](https://dev.mysql.com/downloads/installer/)
- [Manual oficial do MySQL Workbench](https://dev.mysql.com/doc/workbench/en/)

### 2. Crie uma conexão

Abra o MySQL Workbench e conecte-se ao servidor local. Na instalação padrão, o
endereço costuma ser `localhost` e a porta `3306`. Use o usuário e a senha
definidos durante a instalação.

### 3. Execute os scripts nesta ordem

1. `sql/01_criacao_banco.sql`
2. `sql/02_insercao_dados.sql`
3. `sql/03_consultas_basicas.sql`
4. `sql/04_analises_negocio.sql`
5. `sql/05_consultas_avancadas.sql`
6. `sql/06_views.sql`
7. `sql/07_validacoes.sql`

No Workbench, abra cada arquivo, selecione todo o conteúdo e clique no ícone de
raio para executar.

> O primeiro script recria as tabelas do projeto. Não o execute dentro de um
> banco que contenha dados importantes.

## Destaques para apresentar em entrevistas

Você pode explicar o projeto desta forma:

> Desenvolvi um banco relacional de vendas em MySQL, com seis tabelas e regras
> de integridade. Criei consultas para calcular faturamento, lucro, ticket
> médio, cancelamentos e evolução mensal. Também utilizei CTEs e funções de
> janela para comparar meses, ranquear produtos e segmentar clientes.

O arquivo [`docs/RESULTADOS.md`](docs/RESULTADOS.md) contém um resumo executivo
dos principais resultados. O arquivo
[`docs/DESAFIOS_PARA_PRATICAR.md`](docs/DESAFIOS_PARA_PRATICAR.md) contém
exercícios para você modificar e explicar o projeto com segurança.

## Próximas melhorias possíveis

- Criar um dashboard no Power BI ou Excel;
- importar dados de arquivos CSV;
- conectar Python e Pandas ao MySQL;
- adicionar metas mensais e comparar realizado versus planejado;
- publicar capturas das consultas na pasta `imagens`;
- criar uma segunda versão do projeto em PostgreSQL.

## Referências técnicas

- [MySQL — Common Table Expressions](https://dev.mysql.com/doc/refman/8.0/en/with.html)
- [MySQL — Window Functions](https://dev.mysql.com/doc/refman/8.0/en/window-function-descriptions.html)
- [MySQL Workbench](https://dev.mysql.com/doc/workbench/en/)

## Licença

Este projeto está disponibilizado sob a licença MIT e pode ser utilizado para
estudo e portfólio.
