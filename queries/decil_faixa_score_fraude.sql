  -----------------------------------------------------------------------------------------------------
    /*
      6. Análise da eficência do score do modelo
      Entendimento em relação ao percentil de cada faixa do score do modelo e sua eficiência de detecção de fraude
    */
  -----------------------------------------------------------------------------------------------------
WITH cte_fraude_decil AS (
  SELECT
    id_transacao,
    fraude,
    score_fraude_modelo,
    NTILE(10) OVER (ORDER BY score_fraude_modelo) as decil
  FROM
    `ssbx-felipedantas.projeto_modelo_fraude.abt_fraude`
)

SELECT
  decil,
  COUNT(DISTINCT id_transacao) as num_transacoes,
  ROUND(100 * SAFE_DIVIDE(COUNT(DISTINCT CASE WHEN fraude = 1 THEN id_transacao END),COUNT(DISTINCT id_transacao)),2) as pct_transacao_fraude
FROM
  cte_fraude_decil
GROUP BY
  decil
ORDER BY
  decil ASC