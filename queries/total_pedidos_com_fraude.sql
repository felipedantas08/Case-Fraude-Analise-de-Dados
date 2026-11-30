### ANÁLISE DE FRAUDE - DETALHAMENTO DAS SITUAÇÃO PARA ÁREA DE NEGÓCIO ###
  -----------------------------------------------------------------------------------------------------
    /*
      1. Tamanho do problema
      Identificação do quanto a fraude impacta em receita e a característica da transação fraudulenta
      no geral, usando o ticket médio do transacao como parâmetro de avaliação
    */
  -----------------------------------------------------------------------------------------------------
SELECT
  total_transacoes,
  receita_total,
  ROUND(SAFE_DIVIDE(transacoes_com_fraude,total_transacoes) * 100,2) as pct_transacoes_com_fraude,
  ROUND(SAFE_DIVIDE(receita_total_com_fraude,receita_total) * 100,2) as pct_receita_com_fraude,
  ROUND(SAFE_DIVIDE(receita_total_com_fraude,transacoes_com_fraude),2) as tkm_com_fraude,
  ROUND(SAFE_DIVIDE(receita_total_sem_fraude,transacoes_sem_fraude),2) as tkm_sem_fraude
FROM
  (
SELECT
  COUNT(DISTINCT id_transacao) as total_transacoes,
  COUNT(DISTINCT CASE WHEN fraude = 1 THEN id_transacao END) AS transacoes_com_fraude,
  COUNT(DISTINCT CASE WHEN fraude = 0 THEN id_transacao END) AS transacoes_sem_fraude,
  ROUND(SUM(valor_compra),2) as receita_total,
  ROUND(SUM(CASE WHEN fraude = 1 THEN valor_compra ELSE 0 END),2) as receita_total_com_fraude,
  ROUND(SUM(CASE WHEN fraude = 0 THEN valor_compra ELSE 0 END),2) as receita_total_sem_fraude
FROM
  `ssbx-felipedantas.projeto_modelo_fraude.abt_fraude`
WHERE
  TRUE
  --AND nome_pais NOT IN ('Brasil')
  )