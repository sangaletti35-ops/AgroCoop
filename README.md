# AgroCoop

Projeto de banco de dados relacional para uma cooperativa de suinocultura fictícia, inspirado na realidade agroindustrial do Oeste catarinense. O modelo permite identificar quem é responsável por cada lote e a quais cooperativas esse produtor está associado.

Os modelos conceitual e lógico foram desenvolvidos no brModelo Web. Os scripts da estrutura física foram testados no MySQL Community Server 8.4.9.

[Modelo conceitual](#modelo-conceitual) · [Modelo lógico](#modelo-lógico) · [Implementação em MySQL](#implementação-em-mysql) · [Próximos passos](#próximos-passos)

## Modelo conceitual

![Diagrama entidade-relacionamento do AgroCoop](docs/modelo-conceitual.png)

Nesta primeira versão, um cooperado pode participar de várias cooperativas. Por isso, a conta e as datas de entrada e saída ficam no vínculo entre o cooperado e a cooperativa.

- Cada cooperado possui uma ou mais propriedades. Cada propriedade pertence a um único cooperado.
- Uma propriedade pode ter zero ou mais granjas. Cada granja fica em uma única propriedade.
- Uma granja pode estar vazia ou abrigar vários lotes. Cada lote permanece na mesma granja durante todo o ciclo de produção.

## Modelo lógico

O diagrama registra a estrutura inicial. As [alterações posteriores](#evolução-da-estrutura) estão no segundo script.

[![Diagrama das seis tabelas do AgroCoop, com tipos, chaves e restrições](docs/modelo-logico.png)](docs/modelo-logico.png)

Para descobrir quem é responsável por um lote, basta seguir as chaves estrangeiras de `lote` até `granja`, depois até `propriedade` e, por fim, até `cooperado`. Se o produtor participar de duas cooperativas, essa consulta identifica o produtor, mas não determina qual cooperativa recebe o lote.

| Tabela | O que registra | Chaves estrangeiras obrigatórias |
| --- | --- | --- |
| `cooperativa` | Nome, CNPJ, endereço, produtos e clientes | — |
| `cooperado` | Nome, CPF e endereço do produtor | — |
| `associacao` | Vínculo do produtor com uma cooperativa, conta e período de participação | `id_cooperativa` → `cooperativa.Id` e `id_cooperado` → `cooperado.id` |
| `propriedade` | Localidade e proprietário | `id_cooperado` → `cooperado.id` |
| `granja` | Tipo de criação e capacidade de alojamento | `id_propriedade` → `propriedade.id` |
| `lote` | Quantidade de animais, data, valores e nomes dos insumos | `id_granja` → `granja.id` |

### Decisões de modelagem

- **Identificação.** Cada tabela tem uma chave primária `INT` com incremento automático. CPF e CNPJ são campos de texto obrigatórios e únicos, o que preserva zeros à esquerda.
- **Associação.** A relação muitos para muitos ganhou uma tabela com identificador próprio. A data de entrada é obrigatória. A data de saída fica nula enquanto o vínculo estiver ativo.
- **Criação.** Cada granja trabalha com um único tipo de criação nesta versão. Por isso, o lote usa a informação de `granja.tipo_criacao` e dispensa uma coluna própria para a espécie.
- **Insumos.** Os campos `alimento` e `medicamento` guardam nomes. Para apurar gastos, será preciso registrar também quantidades e custos.

### Regras que ainda exigem validação

O modelo conceitual prevê que cada cooperado tenha ao menos uma propriedade. A chave estrangeira obrigatória garante que toda propriedade tenha um cooperado, mas ainda permite cadastrar um cooperado sem propriedade. O mesmo vale para a participação mínima de cooperados e cooperativas em `associacao`.

## Implementação em MySQL

O [script de criação](sql/01_criacao_banco.sql) cria o banco `agrocoop` e suas seis tabelas. Em seguida, cinco comandos `ALTER TABLE` vinculam as tabelas pelas chaves estrangeiras. Esta versão cria apenas a estrutura, sem inserir dados.

### Como executar

1. Conecte o MySQL Workbench a um servidor MySQL 8.4 com permissões para criar o banco, criar e alterar tabelas e referenciar suas chaves.
2. Abra `sql/01_criacao_banco.sql` e execute o arquivo completo em um ambiente onde o banco `agrocoop` ainda não exista ou esteja vazio.
3. Execute [02_alteracoes_estrutura.sql](sql/02_alteracoes_estrutura.sql) uma única vez para adicionar os contatos e ajustar os valores monetários.
4. Atualize o painel **Schemas** e expanda **agrocoop → Tables**.

> Se você já aplicou as alterações manualmente, execute apenas `DESCRIBE cooperado;` e `DESCRIBE lote;` para conferir o resultado. Repetir os scripts pode gerar erros de tabela ou coluna já existente.

### Como conferir os relacionamentos

```sql
SELECT TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'agrocoop'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;
```

A consulta deve retornar cinco linhas. Duas pertencem a `associacao` e as demais a `propriedade`, `granja` e `lote`. Antes do segundo script, o teste em uma instância vazia confirmou 6 tabelas, 31 colunas, 6 chaves primárias e 5 chaves estrangeiras.

![MySQL Workbench com as seis tabelas do AgroCoop e os comandos de criação das chaves estrangeiras](docs/implementacao-mysql.png)

### Ajustes no SQL gerado pelo brModelo Web

- O script cria e seleciona `agrocoop` antes de definir as tabelas. Assim, a execução independe do banco selecionado no Workbench.
- Cada `VARCHAR` recebeu um tamanho máximo. Por exemplo, `cooperado.nome` aceita até 100 caracteres.
- As referências usam a chave primária da tabela de destino. Por exemplo, `propriedade.id_cooperado` aponta para `cooperado.id`.

## Evolução da estrutura

O [segundo script](sql/02_alteracoes_estrutura.sql) usa `DESCRIBE` antes e depois dos comandos `ALTER TABLE`. Compare as colunas `Type`, `Null` e `Key` dos resultados.

| Campo | Estrutura inicial | Após o segundo script |
| --- | --- | --- |
| `cooperado.email` | Ausente | `VARCHAR(255)`, opcional e único quando informado (`Null = YES`, `Key = UNI`) |
| `cooperado.telefone_contato` | Ausente | `VARCHAR(20)`, opcional, preserva zeros e o sinal de + |
| `lote.valor_total` | `FLOAT` | `DECIMAL(12,2)` |
| `lote.lucro` | `FLOAT` | `DECIMAL(12,2)` |

Os valores monetários passam a ter dez dígitos inteiros e duas casas decimais para registrar centavos com precisão. No teste com MySQL 8.4.9, o banco passou de 31 para 33 colunas e manteve as seis tabelas e as cinco chaves estrangeiras.

### Exercício opcional de alteração e exclusão

O [exercício de DROP e DESCRIBE](sql/exercicios/01_drop_e_describe.sql) reproduz a prática de ajustar o tamanho do telefone e renomear a coluna. Execute o arquivo na mesma sessão. Ele usa uma tabela temporária independente dos cadastros do AgroCoop.

- `DROP COLUMN` exclui apenas a coluna `teste`. O último `DESCRIBE` mostra que `id` e `telefone_contato` permanecem.
- `DROP TABLE` exclui uma tabela inteira. O exercício usa `DROP TEMPORARY TABLE` para limitar a exclusão à tabela temporária da sessão.

## Próximos passos

- Inserir dados fictícios e testar as restrições de CPF, CNPJ e integridade referencial.
- Validar a quantidade de animais e a capacidade de cada granja.
- Separar a entrada e a saída dos lotes para calcular o tempo de permanência. O campo atual `data_entrada_saida` registra apenas um instante.
- Definir como impedir vínculos ativos duplicados sem perder o histórico de quem saiu e voltou à cooperativa.
- Elaborar relatórios de ocupação das granjas com consultas SQL.
