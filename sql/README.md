# ![AgroCoop · Guia de SQL](../docs/guia-sql.png)

[← Apresentação e modelos](../README.md) · [Execução](#como-executar) · [Estrutura](#estrutura-do-banco) · [Preços](#relatório-de-preços) · [Propriedades](#cooperados-e-propriedades)

## Como executar

Abra os scripts no MySQL Workbench em uma conexão de desenvolvimento. Comece com o banco `agrocoop` vazio ou ainda inexistente. A sequência foi testada no MySQL Community Server 8.4.9.

**Execute uma vez** os arquivos de estrutura e cadastro (01 a 04 e 06). **Repita à vontade** as consultas de leitura (05 e 07).

| Ordem | Arquivo | Finalidade |
| --- | --- | --- |
| 01 | [Criação do banco](01_criacao_banco.sql) | Cria as seis tabelas iniciais e seus vínculos. |
| 02 | [Alterações de estrutura](02_alteracoes_estrutura.sql) | Adiciona os contatos e ajusta a precisão dos valores monetários. |
| 03 | [Tabela de produtos](03_criacao_tabela_produto.sql) | Cria o catálogo e vincula cada produto a uma cooperativa. |
| 04 | [Dados fictícios](04_insercao_dados.sql) | Cadastra a Cooperativa Vale do Oeste e dez produtos. Execute o arquivo inteiro na mesma conexão. |
| 05 | [Consultas de produtos](05_consultas_produtos.sql) | Filtra, ordena e resume os preços do catálogo. |
| 06 | [Cooperados e propriedades](06_cooperados_propriedades.sql) | Cadastra cinco produtores e sete propriedades. |
| 07 | [Consultas com relacionamentos](07_consultas_relacionamentos.sql) | Confere CPFs, relaciona imóveis e produtores e resume preços por cooperativa. |

## Estrutura do banco

| Etapa | Tabelas | Colunas | Chaves estrangeiras |
| --- | ---: | ---: | ---: |
| 01 · Estrutura inicial | 6 | 31 | 5 |
| 02 · Contatos e valores monetários | 6 | 33 | 5 |
| 03 · Catálogo de produtos | 7 | 38 | 6 |

<details>
<summary><strong>Ver as sete tabelas e as decisões de modelagem</strong></summary>

| Tabela | O que registra | Chaves estrangeiras obrigatórias |
| --- | --- | --- |
| `cooperativa` | Nome, CNPJ, endereço, clientes e o campo original de produtos | — |
| `cooperado` | Nome, CPF, endereço, e-mail e telefone | — |
| `associacao` | Vínculo do produtor com uma cooperativa, conta e período de participação | `id_cooperativa` → `cooperativa.Id` e `id_cooperado` → `cooperado.id` |
| `propriedade` | Localidade e proprietário | `id_cooperado` → `cooperado.id` |
| `granja` | Tipo de criação e capacidade de alojamento | `id_propriedade` → `propriedade.id` |
| `lote` | Quantidade de animais, data, valores e nomes dos insumos | `id_granja` → `granja.id` |
| `produto` | Nome, descrição e preço do item | `id_cooperativa` → `cooperativa.Id` |

### Decisões de modelagem

- **Identificação.** Cada tabela tem uma chave primária `INT` com incremento automático. CPF e CNPJ são campos de texto obrigatórios e únicos, o que preserva zeros à esquerda.
- **Associação.** A relação muitos para muitos ganhou uma tabela com identificador próprio. A data de entrada é obrigatória. A data de saída fica nula enquanto o vínculo estiver ativo.
- **Criação.** Cada granja trabalha com um único tipo de criação nesta versão. Por isso, o lote usa a informação de `granja.tipo_criacao` e dispensa uma coluna própria para a espécie.
- **Insumos.** Os campos `alimento` e `medicamento` guardam nomes. Para apurar gastos, será preciso registrar também quantidades e custos.

### Regras que ainda exigem validação

O modelo conceitual prevê que cada cooperado tenha ao menos uma propriedade. A chave estrangeira obrigatória garante que toda propriedade tenha um cooperado, mas ainda permite cadastrar um cooperado sem propriedade. O mesmo vale para a participação mínima de cooperados e cooperativas em `associacao`.

Para descobrir quem é responsável por um lote, basta seguir as chaves estrangeiras de `lote` até `granja`, depois até `propriedade` e, por fim, até `cooperado`. Se o produtor participar de duas cooperativas, essa consulta identifica o produtor, mas não determina qual cooperativa recebe o lote.

</details>

<details>
<summary><strong>Conferir as chaves estrangeiras no MySQL</strong></summary>

```sql
SELECT TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'agrocoop'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;
```

Após o arquivo 03, a consulta retorna seis chaves estrangeiras. Duas pertencem a `associacao` e as demais a `propriedade`, `granja`, `lote` e `produto`.

</details>

### Ajustes no SQL gerado pelo brModelo Web

- O script cria e seleciona `agrocoop` antes de definir as tabelas. Assim, a execução independe do banco selecionado no Workbench.
- Cada `VARCHAR` recebeu um tamanho máximo. Por exemplo, `cooperado.nome` aceita até 100 caracteres.
- As referências usam a chave primária da tabela de destino. Por exemplo, `propriedade.id_cooperado` aponta para `cooperado.id`.

## Evolução da estrutura

O [segundo script](02_alteracoes_estrutura.sql) usa `DESCRIBE` antes e depois dos comandos `ALTER TABLE`. Compare as colunas `Type`, `Null` e `Key` dos resultados.

| Campo | Estrutura inicial | Após o segundo script |
| --- | --- | --- |
| `cooperado.email` | Ausente | `VARCHAR(255)`, opcional e único quando informado (`Null = YES`, `Key = UNI`) |
| `cooperado.telefone_contato` | Ausente | `VARCHAR(20)`, opcional, preserva zeros e o sinal de + |
| `lote.valor_total` | `FLOAT` | `DECIMAL(12,2)` |
| `lote.lucro` | `FLOAT` | `DECIMAL(12,2)` |

Os valores monetários passam a ter dez dígitos inteiros e duas casas decimais para registrar centavos com precisão. No teste com MySQL 8.4.9, o banco passou de 31 para 33 colunas e manteve as seis tabelas e as cinco chaves estrangeiras.

### Exercício opcional de alteração e exclusão

O [exercício de DROP e DESCRIBE](exercicios/01_drop_e_describe.sql) reproduz a prática de ajustar o tamanho do telefone e renomear a coluna. Execute o arquivo na mesma sessão. Ele usa uma tabela temporária independente dos cadastros do AgroCoop.

- `DROP COLUMN` exclui apenas a coluna `teste`. O último `DESCRIBE` mostra que `id` e `telefone_contato` permanecem.
- `DROP TABLE` exclui uma tabela inteira. O exercício usa `DROP TEMPORARY TABLE` para limitar a exclusão à tabela temporária da sessão.

### Do campo de texto ao catálogo de produtos

Ao cadastrar um segundo produto com `UPDATE`, o novo nome substituía o anterior em `cooperativa.produtos`. A tabela `produto` resolve esse problema com uma linha por item. Cada linha tem nome, descrição, preço e uma chave estrangeira obrigatória que aponta para `cooperativa.Id`.

O script 03 preserva a coluna antiga e seus valores. O catálogo usa apenas a nova tabela. O script 04 usa `LAST_INSERT_ID()` para associar os dez itens à cooperativa recém-criada, mesmo que o identificador dela seja diferente de 1.

## Relatório de preços

Quanto custaria comprar uma unidade de cada produto? Com os dados de exemplo, a última consulta do [arquivo 05](05_consultas_produtos.sql) produz o seguinte resumo.

| Produtos | Menor preço | Maior preço | Preço médio | Uma unidade de cada |
| ---: | ---: | ---: | ---: | ---: |
| 10 | R$ 15,90 | R$ 35,90 | R$ 24,42 | R$ 244,20 |

![Consulta com COUNT, MIN, MAX, AVG, ROUND e SUM e resultado no MySQL Workbench](../docs/relatorio-precos.png)

As consultas anteriores permitem conferir o catálogo por faixa de preço e por nome. As duas formas de filtrar de R$ 15,00 a R$ 25,00 incluem os limites e retornam seis produtos. Com `LIKE`, dois nomes começam com “Linguiça”, três contêm “suína” e um termina em “defumado”.

## Cooperados e propriedades

O [script 06](06_cooperados_propriedades.sql) usa o CPF único para localizar o identificador de cada cooperado. A propriedade guarda esse identificador em `id_cooperado`. Isso permite cadastrar vários imóveis para o mesmo produtor, mesmo quando o endereço dele difere da localidade do imóvel.

### Quem possui mais de uma propriedade?

```sql
SELECT cooperado.nome, COUNT(propriedade.id) AS propriedades
FROM cooperado
INNER JOIN propriedade ON cooperado.id = propriedade.id_cooperado
GROUP BY cooperado.id, cooperado.nome
HAVING COUNT(propriedade.id) > 1
ORDER BY cooperado.nome;
```

| Cooperado | Propriedades |
| --- | ---: |
| Carlos Alberto Bianchi | 2 |
| Maria Helena Rossi | 2 |

O `INNER JOIN` retorna uma linha por propriedade. O `GROUP BY` reúne as sete linhas por produtor e usa o identificador para separar homônimos. O `HAVING` mantém os dois produtores com mais de um imóvel.

Na última consulta do [script 07](07_consultas_relacionamentos.sql), `WHERE cooperado.nome LIKE 'C%'` seleciona os nomes antes do agrupamento. Só Carlos Alberto Bianchi passa pelos dois filtros.

### Como detectar caracteres invisíveis no CPF?

Durante o cadastro, alguns CPFs pareciam desalinhados. A primeira consulta do script 07 usa `LENGTH` para conferir o tamanho em bytes e `HEX` para revelar tabulações (`09`). A expressão `TRIM(REPLACE(cpf, CHAR(9), ''))` remove as tabulações e os espaços das extremidades apenas no resultado da consulta. Os dados gravados permanecem intactos.

## Próximos passos

- Cadastrar granjas e lotes fictícios e comparar a quantidade de animais com a capacidade de alojamento.
- Testar as restrições de CPF, CNPJ e integridade referencial.
- Separar a entrada e a saída dos lotes para calcular o tempo de permanência. O campo atual `data_entrada_saida` registra apenas um instante.
- Definir como impedir vínculos ativos duplicados sem perder o histórico de quem saiu e voltou à cooperativa.
- Elaborar relatórios de ocupação das granjas com consultas SQL.

[Voltar à apresentação do AgroCoop](../README.md)
