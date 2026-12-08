# Análise de Fraude: Deepdive da situação e do Modelo
Utilizando SQL, foi realizada uma análise de uma base contendo **150.000 transações** com o objetivo de identificar a situação atual desses pedidos em relação ao risco de fraude e seu modelo de score adotado. À partir disso, gerar insights para tomada de decisão sobre revisão do modelo e outras medidas pertinentes para melhorias no processo existente
##
## Contexto do problema:

Uma empresa de meio de pagamentos está revisando sua base de pedidos, analisando detalhadamente as características dos pedidos que são fraude em seu histórico. A empresa possui um modelo de identificação de fraude, que atribui um **score de 0 até 100 que quanto maior o score, maior o risco do pedido ser fraude**, porém, este modelo não passou por revisão
 
Essa análise responder os seguintes pontos:

 **1. A fraude tem maior concentração em quais contextos?** Quais atributos o pedido tem mais chance de ser fraude. Valor do pedido, região de compra, período, por exemplo

 **2. O modelo de score está sendo eficiente?** Os pedidos com fraude estão sendo barrados com sucesso sem bloquear quantidades significativas de pedidos reais

 **3. Avaliação manual dos pedidos** Quando e em quais situações vale concentrar mais esforços para criação de um fluxo de revisão manual?