# Projeto: Modelagem Lógica de Banco de Dados para E-commerce

Este projeto replica a modelagem lógica de um banco de dados para um cenário de e-commerce, baseado em um modelo conceitual refinado. O foco é na criação de um esquema relacional que atenda às necessidades de um sistema de comércio eletrônico, considerando entidades como clientes (pessoas físicas - PF e jurídicas - PJ), produtos, pedidos, estoques, fornecedores, vendedores, formas de pagamento e entregas.

O esquema lógico foi mapeado a partir de um modelo EER (Enhanced Entity-Relationship).

## Objetivo

Relembrando o objetivo principal: Aplicar o mapeamento do modelo conceitual para o lógico, refinando o cenário de e-commerce com os pontos mencionados. O projeto inclui:
- Criação do script SQL para o esquema do banco.
- Persistência de dados para testes (inserções de exemplo não incluídas no schema principal, mas sugeridas para validação).
- Queries SQL complexas cobrindo cláusulas como SELECT, WHERE, ORDER BY, HAVING, JOINs, e expressões derivadas (ex.: cálculos de totais).

Perguntas de negócio que embasam as queries:
- Quantos pedidos foram feitos por cada cliente?
- Algum vendedor também é fornecedor?
- Relação de produtos, fornecedores e estoques.
- Relação de nomes dos fornecedores e nomes dos produtos.
- Outras: Produtos mais vendidos, entregas em andamento, média de valor por tipo de cliente, etc.

## Arquivos
- `ecommerce_schema.sql` - DDL para criar o esquema.
- `query.sql` - Consultas exemplo cobrindo SELECT, WHERE, derived attributes, ORDER BY, HAVING, JOINs e agregações.
- `EER_Diagrama.mwb.bak`

## Instruções de Setup

1. **Requisitos**:
   - MySQL Server instalado (versão 8.0+ recomendada).
   - Cliente MySQL (ex.: MySQL Workbench ou linha de comando).

2. **Criação do Banco**:
   - Execute o script `ecommerce_schema.sql` no MySQL:
     ```
     mysql -u root -p < ecommerce_schema.sql
     ```
     Ou cole o conteúdo diretamente no Workbench.
    - Rode `query.sql` para ver os resultados demonstrativos.

## Perguntas que as queries respondem (exemplos)
- Quantos pedidos foram feitos por cada cliente?
- Algum vendedor também é fornecedor?
- Qual a relação entre produtos, fornecedores e estoques?
- Quais fornecedores fornecem determinado produto e por qual preço?
- Qual o valor derivado total por pedido?

## 📜 Licença

Este projeto é distribuído sob a licença MIT. Sinta-se à vontade para usar e modificar conforme suas necessidades.