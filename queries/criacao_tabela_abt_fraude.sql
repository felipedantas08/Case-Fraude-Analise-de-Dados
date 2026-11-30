----------------- PROJETO ANÁLISE DE FRAUDE -----------------
----------------- Consolidação dos Dados --------------------

-- Etapa 1. Verificação das informações que estão espalhadas pelo banco de dados fornecido
-- Etapa 2. Analisar o que entra ou não na tabela final
-- Etapa 3. Fazer a consulta que cria a consolidada com o nome abt_fraude

-- Refinando as tabelas que serão usadas, selecionando os campos relevantes para a análise --

BEGIN

CREATE OR REPLACE TABLE `ssbx-felipedantas.projeto_modelo_fraude.abt_fraude` -- Comando para criar ou substituir uma tabela usando a consulta à seguir
AS
(
WITH 
  cte_transacoes as ( -- Selecionando informações relevantes na identificação da compra, que receberá as outras informações
    SELECT
      id_transacao,
      DATE(data_compra, 'America/Sao_Paulo') as data_compra_tranformada, -- Transformação para o horário de Brasília
      canal_venda,
      pais, -- Está em Sigla e o ideal é ter o nome para análise
      produto,
      categoria_produto, -- Está em Código e o ideal é ter o nome para análise
      entrega_doc_1,
      entrega_doc_2,
      entrega_doc_3,
      SUM(valor_compra) as valor_compra
    FROM
      `ssbx-felipedantas.projeto_modelo_fraude.transacoes`
    WHERE
      is_teste = 0 -- Filtrando pedidos teste (indica que foi feito internamente e cancelado para fins de testes de plataforma)
    GROUP BY
      id_transacao,data_compra_tranformada,canal_venda,pais,produto,categoria_produto,entrega_doc_1,entrega_doc_2,entrega_doc_3
    
  ),
  
  cte_categ AS ( -- Nome das Categorias dos Produtos para inserir na tabela final apenas o nome
    SELECT DISTINCT
      id_categoria,
      departamento, -- identificação do departamento para agrupar característica de produto inserido
      nivel_risco_categoria
    FROM
      `ssbx-felipedantas.projeto_modelo_fraude.dim_categorias`
  ),
  
  cte_paises AS ( -- Nome dos Países para inserir na tabela final apenas o nome
    SELECT DISTINCT
      sigla_pais,
      nome_pais,
      regiao
    FROM
      `ssbx-felipedantas.projeto_modelo_fraude.dim_paises`
  ),
  
  cte_scores_comp AS ( -- Puxando os scores comportamentais para entrar na tabela final
    SELECT DISTINCT
      id_transacao,
      score_1,
      score_2,
      score_4,
      score_5,
      score_7
    FROM
      `ssbx-felipedantas.projeto_modelo_fraude.scores_comportamentais`
  ),
  
  cte_scores_fin AS ( -- Puxando os scores financeiros para entrar na tabela final
    SELECT DISTINCT
      id_transacao,
      score_3,
      score_6,
      score_9,
      score_10
    FROM
      `ssbx-felipedantas.projeto_modelo_fraude.scores_financeiros`
  ),
  
  cte_scores_modelo AS ( -- Puxando os scores do modelo para entrar na tabela final
    SELECT DISTINCT
      id_transacao,
      score_8,
      score_fraude_modelo,
      fraude
    FROM
      `ssbx-felipedantas.projeto_modelo_fraude.scores_modelo`
  )

-- Consulta final que une as informações das outras CTEs, gerando a tabela final que será criada
SELECT
  t.id_transacao,
  t.data_compra_tranformada as data_compra,
  t.canal_venda,
  IFNULL(p.nome_pais,'-') as nome_pais, -- Puxando o nome do país, tirando o código
  IFNULL(p.regiao,'-') as regiao_pais, -- Puxando o continente do país, tirando o código
  t.produto,
  IFNULL(cc.departamento,'-') as nome_categoria, -- Puxando o nome da categoria, tirando o código
  IFNULL(cc.nivel_risco_categoria,'-') as nivel_risco_categoria, -- Puxando o risco atribuído da categoria, tirando o código
  t.entrega_doc_1,
  t.entrega_doc_2,
  t.entrega_doc_3,
  sc.score_1,
  sc.score_2,
  sf.score_3,
  sc.score_4,
  sc.score_5,
  sf.score_6,
  sc.score_7,
  sm.score_8,
  sf.score_9,
  sf.score_10,
  sm.score_fraude_modelo,
  sm.fraude,
  SUM(t.valor_compra) as valor_compra
FROM
  cte_transacoes t -- Tabela principal para inserir as outras informações das outras CTEs
    LEFT JOIN cte_categ cc ON -- Informação de nome de categoria
      t.categoria_produto = cc.id_categoria
    LEFT JOIN cte_paises p ON -- Informação do nome do país de compra
      t.pais = p.sigla_pais
    LEFT JOIN cte_scores_comp sc ON -- Informação do score de comportamento
      t.id_transacao = sc.id_transacao
    LEFT JOIN cte_scores_fin sf ON -- Informação do score financeiro
      t.id_transacao = sf.id_transacao
    LEFT JOIN cte_scores_modelo sm ON -- Informação do score do modelo
      t.id_transacao = sm.id_transacao
GROUP BY
  ALL);

END
