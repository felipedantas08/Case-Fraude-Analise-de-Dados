  -----------------------------------------------------------------------------------------------------
    /*
      4. Análise por faixa de Ticket Médio
      Analisar se a categorização de risco existente na base está eficiente para identificação de fraude
    */
  -----------------------------------------------------------------------------------------------------

SELECT
  CASE
    WHEN receita_transacao < 100   THEN '1. Menor que 100'
    WHEN receita_transacao < 500   THEN '2. Entre 100 e 500'
    ELSE                                '3. 500 ou maior'      
  END as faixa_transacao,
  COUNT(DISTINCT id_transacao) as transacoes_totais,
  COUNT(DISTINCT CASE WHEN fraude = 1 THEN id_transacao END) as transacoes_com_fraude,
  ROUND(100 * (SAFE_DIVIDE(COUNT(DISTINCT CASE WHEN fraude = 1 THEN id_transacao END),COUNT(DISTINCT id_transacao))),2) as pct_transacoes_com_fraude
FROM
  (
    SELECT DISTINCT
      id_transacao,
      fraude,
      SUM(valor_compra) as receita_transacao
    FROM
      `ssbx-felipedantas.projeto_modelo_fraude.abt_fraude`
    GROUP BY
      ALL
    ORDER BY
      receita_transacao DESC
  )
GROUP BY
  faixa_transacao
ORDER BY
  faixa_transacao ASC