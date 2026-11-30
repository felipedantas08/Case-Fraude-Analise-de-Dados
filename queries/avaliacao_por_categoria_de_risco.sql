  -----------------------------------------------------------------------------------------------------
    /*
      3. Avaliação da classificação da categoria de risco
      Analisar se a categorização de risco existente na base está eficiente para identificação de fraude
    */
  -----------------------------------------------------------------------------------------------------
SELECT
  nivel_risco_categoria,
  COUNT(DISTINCT id_transacao) as transacoes_totais,
  COUNT(DISTINCT CASE WHEN fraude = 1 THEN id_transacao END) as transacoes_com_fraude,
  ROUND(100 * (SAFE_DIVIDE(COUNT(DISTINCT CASE WHEN fraude = 1 THEN id_transacao END),COUNT(DISTINCT(id_transacao)))),2) as pct_transacoes_com_fraude
FROM
  `ssbx-felipedantas.projeto_modelo_fraude.abt_fraude`
GROUP BY
  nivel_risco_categoria