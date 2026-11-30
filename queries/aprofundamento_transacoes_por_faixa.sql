  -----------------------------------------------------------------------------------------------------
    /*
      5. Aprofundamento dos transacoes por faixa
      Entender em qual faixa de transacao está a maior parte das transações no geral, entendendo qual o potencial de receita perdido por faixa
    */
  -----------------------------------------------------------------------------------------------------

WITH cte_transacoes_totais as (
  SELECT
    *,
    CASE
      WHEN receita_transacao < 100   THEN  '1. Menor que 100'
      WHEN receita_transacao < 500   THEN  '2. Entre 100 e 500'
      WHEN receita_transacao >= 500  THEN  '3. 500 ou maior'   
      ELSE                                 '4. Valor NULL'
    END as faixa_transacao
  FROM (
    SELECT
        id_transacao,
        fraude,
        ROUND(SUM(valor_compra),2) as receita_transacao
      FROM
        `ssbx-felipedantas.projeto_modelo_fraude.abt_fraude`
      GROUP BY
        ALL
      ORDER BY
        receita_transacao DESC
    )
)

SELECT
  faixa_transacao,
  COUNT(DISTINCT id_transacao) as transacoes_totais,
  COUNT(DISTINCT CASE WHEN fraude = 1 THEN id_transacao END) AS transacoes_com_fraude,
  ROUND(100 * (SAFE_DIVIDE(COUNT(DISTINCT CASE WHEN fraude = 1 THEN id_transacao END),COUNT(DISTINCT id_transacao))),2) as pct_transacoes_com_fraude,
  ROUND(SUM(receita_transacao),2) as receita_total,
  ROUND(SUM(CASE WHEN fraude = 1 THEN receita_transacao END),2) as receita_fraude,
  ROUND(SUM(receita_transacao) - SUM(CASE WHEN fraude = 1 THEN receita_transacao END),2) as receita_real,
  ROUND((SAFE_DIVIDE(SUM(receita_transacao),COUNT(DISTINCT id_transacao))),2) as tkm_transacoes_total,
  ROUND((SAFE_DIVIDE(SUM(CASE WHEN fraude = 1 THEN receita_transacao END),COUNT(DISTINCT CASE WHEN fraude = 1 THEN id_transacao END))),2) as tkm_transacoes_com_fraude,
FROM
  cte_transacoes_totais
WHERE
  TRUE
  AND faixa_transacao NOT IN ('4. Valor NULL')
GROUP BY
  faixa_transacao