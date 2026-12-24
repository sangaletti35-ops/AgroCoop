# AgroCoop

Projeto de banco de dados relacional para uma cooperativa de suinocultura fictícia, inspirado na realidade agroindustrial do Oeste catarinense. O modelo permite identificar quem é responsável por cada lote e a quais cooperativas esse produtor está associado.

**Etapa atual** — Modelagem lógica no brModelo Web. A implementação em MySQL será a próxima etapa.

[Modelo conceitual](#modelo-conceitual) · [Modelo lógico](#modelo-lógico) · [Próximos passos](#próximos-passos)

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

## Próximos passos

- Usar `DECIMAL(12,2)` para `valor_total` e `lucro` no MySQL. O diagrama usa `FLOAT` provisoriamente.
- Definir os limites dos campos de texto e validar a quantidade de animais e a capacidade de cada granja.
- Separar a entrada e a saída dos lotes para calcular o tempo de permanência. O campo atual `data_entrada_saida` registra apenas um instante.
- Definir como impedir vínculos ativos duplicados sem perder o histórico de quem saiu e voltou à cooperativa.
