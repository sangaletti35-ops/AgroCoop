# AgroCoop
Banco de dados relacional para gestão de uma cooperativa de suinocultura, desenvolvido em MySQL e inspirado na realidade agroindustrial do Oeste catarinense.

## Modelo conceitual

![Diagrama entidade-relacionamento do AgroCoop](docs/modelo-conceitual.png)

Nesta primeira versão, um cooperado pode participar de várias cooperativas. Por isso, a conta e as datas de entrada e saída ficam no vínculo entre o cooperado e a cooperativa.

- Cada cooperado possui uma ou mais propriedades. Cada propriedade pertence a um único cooperado.
- Uma propriedade pode ter zero ou mais granjas. Cada granja fica em uma única propriedade.
- Uma granja pode estar vazia ou abrigar vários lotes. Cada lote permanece na mesma granja durante todo o ciclo de produção.
