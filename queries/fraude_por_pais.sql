 -----------------------------------------------------------------------------------------------------
    /*
      2. Fraude por país
      Analisar as praças que possuem maior percentual de transacoes fraudulentos e suas respectivas
      características
    */
  -----------------------------------------------------------------------------------------------------

SELECT DISTINCT
  nome_pais,
  ROUND(SUM(valor_compra) ,2) as receita_total,
  COUNT(DISTINCT id_transacao) as transacoes_totais,
  ROUND(100 * SAFE_DIVIDE(SUM(CASE WHEN fraude = 1 THEN valor_compra END),SUM(valor_compra)),2) as pct_receita_fraude,
  ROUND(100 * SAFE_DIVIDE(COUNT(DISTINCT CASE WHEN fraude = 1 THEN id_transacao END),COUNT(DISTINCT id_transacao)),2) as pct_transacoes_fraude,
  ROUND(SAFE_DIVIDE(SUM(CASE WHEN fraude = 0 THEN valor_compra END),COUNT(DISTINCT CASE WHEN fraude = 0 THEN id_transacao END)),2) as tkm_sem_fraude,
  ROUND(SAFE_DIVIDE(SUM(CASE WHEN fraude = 1 THEN valor_compra END),COUNT(DISTINCT CASE WHEN fraude = 1 THEN id_transacao END)),2) as tkm_com_fraude
FROM
  `ssbx-felipedantas.projeto_modelo_fraude.abt_fraude`
GROUP BY
  nome_pais
ORDER BY
  receita_total DESC