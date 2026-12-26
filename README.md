# ![AgroCoop · Banco de dados para a suinocultura](docs/agrocoop.png)

**Quem é o responsável por cada lote de suínos?** O AgroCoop acompanha o caminho do lote até o produtor em uma cooperativa fictícia inspirada na agroindústria do Oeste catarinense.

Os modelos conceitual e lógico foram desenvolvidos no **brModelo Web** e a implementação foi feita em **MySQL**.

**[Explorar o guia de SQL e os sete scripts →](sql/)**

Acompanhe a evolução do banco, os cadastros com dados fictícios e os relatórios de preços e propriedades.

## Modelo conceitual

Um cooperado pode participar de várias cooperativas. Cada vínculo guarda a conta e as datas de entrada e saída, preservando o histórico de participação.

![Diagrama de entidades e relacionamentos do AgroCoop](docs/modelo-conceitual.png)

## Modelo lógico

As chaves estrangeiras ligam cada lote ao produtor pelo caminho **lote → granja → propriedade → cooperado**. O diagrama mostra as seis tabelas iniciais.

[![Modelo lógico inicial com tipos, chaves e restrições](docs/modelo-logico.png)](docs/modelo-logico.png)

## Modelo físico

A captura mostra a [criação das seis tabelas no MySQL Workbench](sql/01_criacao_banco.sql). O banco passou a ter **sete tabelas** quando o [catálogo de produtos](sql/03_criacao_tabela_produto.sql) ganhou uma linha por item.

![Banco agrocoop no MySQL Workbench com as seis tabelas iniciais e suas chaves estrangeiras](docs/implementacao-mysql.png)

## Contato

**Mauricio Sangaletti** · [sangaletti34@gmail.com](mailto:sangaletti34@gmail.com) · [GitHub](https://github.com/sangaletti35-ops)
