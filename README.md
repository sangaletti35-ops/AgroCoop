# AgroCoop

Projeto de banco de dados relacional para uma cooperativa de suinocultura fictícia, inspirado na realidade agroindustrial do Oeste catarinense. O modelo permite identificar quem é responsável por cada lote e a quais cooperativas esse produtor está associado.

Os modelos conceitual e lógico foram desenvolvidos no brModelo Web. A primeira versão da estrutura física foi testada no MySQL Community Server 8.4.9.

[Modelo conceitual](#modelo-conceitual) · [Modelo lógico](#modelo-lógico) · [Implementação em MySQL](#implementação-em-mysql) · [Próximos passos](#próximos-passos)

## Modelo conceitual

![Diagrama entidade-relacionamento do AgroCoop](docs/modelo-conceitual.png)

Nesta primeira versão, um cooperado pode participar de várias cooperativas. Por isso, a conta e as datas de entrada e saída ficam no vínculo entre o cooperado e a cooperativa.

- Cada cooperado possui uma ou mais propriedades. Cada propriedade pertence a um único cooperado.
- Uma propriedade pode ter zero ou mais granjas. Cada granja fica em uma única propriedade.
- Uma granja pode estar vazia ou abrigar vários lotes. Cada lote permanece na mesma granja durante todo o ciclo de produção.

## Modelo lógico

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
3. Atualize o painel **Schemas** e expanda **agrocoop → Tables**.

> Execute o script apenas uma vez por ambiente vazio. O `IF NOT EXISTS` protege somente a criação do banco. Se as tabelas já existem, use a consulta abaixo para conferir os vínculos.

### Como conferir os relacionamentos

```sql
SELECT TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'agrocoop'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;
```

A consulta deve retornar cinco linhas. Duas pertencem a `associacao` e as demais a `propriedade`, `granja` e `lote`. O teste em uma instância vazia confirmou 6 tabelas, 31 colunas, 6 chaves primárias e 5 chaves estrangeiras.

![MySQL Workbench com as seis tabelas do AgroCoop e os comandos de criação das chaves estrangeiras](docs/implementacao-mysql.png)

### Ajustes no SQL gerado pelo brModelo Web

- O script cria e seleciona `agrocoop` antes de definir as tabelas. Assim, a execução independe do banco selecionado no Workbench.
- Cada `VARCHAR` recebeu um tamanho máximo. Por exemplo, `cooperado.nome` aceita até 100 caracteres.
- As referências usam a chave primária da tabela de destino. Por exemplo, `propriedade.id_cooperado` aponta para `cooperado.id`.

## Próximos passos

- Inserir dados fictícios e testar as restrições de CPF, CNPJ e integridade referencial.
- Migrar `valor_total` e `lucro` de `FLOAT` para `DECIMAL(12,2)` com `ALTER TABLE` para representar valores monetários com precisão decimal.
- Validar a quantidade de animais e a capacidade de cada granja.
- Separar a entrada e a saída dos lotes para calcular o tempo de permanência. O campo atual `data_entrada_saida` registra apenas um instante.
- Definir como impedir vínculos ativos duplicados sem perder o histórico de quem saiu e voltou à cooperativa.
- Elaborar relatórios de ocupação das granjas com consultas SQL.
