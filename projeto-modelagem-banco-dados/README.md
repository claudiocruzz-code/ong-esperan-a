# Modelagem de banco de dados — ONG Esperança

## Objetivo e escopo

Este projeto transforma o minimundo da ONG Esperança em um modelo relacional para organizar pessoas, equipes, projetos sociais, atividades, campanhas e doações. Ele demonstra modelagem conceitual, visão lógica normalizada e implementação física em PostgreSQL.

O escopo cobre:

- cadastro básico de pessoas e seus perfis de voluntário ou participante;
- vínculo de voluntários a projetos e de participantes a atividades;
- atividades pertencentes a projetos e campanhas de arrecadação;
- registro de doações, inclusive doações anônimas ou não vinculadas a uma campanha;
- atribuição de responsáveis financeiros e jurídicos a projetos.

O esquema é um exercício autônomo de banco de dados. Não altera nem conecta o site estático, o formulário HTML ou qualquer serviço externo.

[Baixar a versão resumida em uma folha A3](ONG-Esperanca-Modelo-ER-uma-folha.pdf) — inclui o DER completo e notas de escopo e normalização. O [PDF completo](ONG-Esperanca-Modelagem-de-Banco-de-Dados.pdf) também está disponível, com toda a documentação e apêndices SQL.

## Minimundo

A ONG mantém dados básicos de pessoas. Uma pessoa pode atuar como voluntária, participante, ambas ou nenhuma dessas opções. Voluntários colaboram em projetos sociais; projetos organizam atividades, nas quais participantes podem se inscrever. A participação de cada pessoa em uma atividade é registrada separadamente.

Projetos podem ter campanhas de arrecadação e cada campanha pode receber várias doações. Uma doação pode ser associada a uma campanha ou permanecer sem campanha. Quando o doador é conhecido, ele pode ser relacionado a um cadastro de pessoa; doações anônimas não armazenam essa associação. Cada projeto pode ter uma ou mais pessoas designadas como responsáveis financeiros e/ou jurídicos. Uma mesma pessoa pode exercer os dois tipos de responsabilidade.

## Modelo entidade-relacionamento

![Diagrama ER lógico da ONG Esperança](diagrama-der.png)

```mermaid
erDiagram
    PESSOA {
        bigint pessoa_id PK
        varchar nome
        varchar email UK
        varchar telefone
        timestamptz criado_em
    }

    VOLUNTARIO {
        bigint pessoa_id PK, FK
        date inicio_voluntariado
        date fim_voluntariado
    }

    PARTICIPANTE {
        bigint pessoa_id PK, FK
        date cadastrado_em
        text observacoes
    }

    PROJETO {
        bigint projeto_id PK
        varchar nome
        text descricao
        varchar status
        date inicio_em
        date fim_em
    }

    VOLUNTARIO_PROJETO {
        bigint voluntario_id PK, FK
        bigint projeto_id PK, FK
        date inicio_em
        date fim_em
        varchar funcao
    }

    ATIVIDADE {
        bigint atividade_id PK
        bigint projeto_id FK
        varchar nome
        text descricao
        timestamptz inicio_em
        timestamptz fim_em
        varchar local
    }

    PARTICIPACAO {
        bigint atividade_id PK, FK
        bigint participante_id PK, FK
        timestamptz inscrito_em
        varchar status
    }

    ATIVIDADE_VOLUNTARIO {
        bigint atividade_id PK, FK
        bigint voluntario_id PK, FK
        timestamptz atribuido_em
    }

    RESPONSABILIDADE_PROJETO {
        bigint projeto_id PK, FK
        bigint pessoa_id PK, FK
        varchar tipo_responsabilidade PK
        date inicio_em
        date fim_em
    }

    CAMPANHA {
        bigint campanha_id PK
        bigint projeto_id FK
        varchar nome
        text descricao
        date inicio_em
        date fim_em
        numeric meta_valor
        varchar status
    }

    DOACAO {
        bigint doacao_id PK
        bigint campanha_id FK
        bigint doador_pessoa_id FK
        numeric valor
        date recebida_em
        varchar forma
        boolean anonima
        text observacoes
    }

    PESSOA ||--o| VOLUNTARIO : "pode ter perfil"
    PESSOA ||--o| PARTICIPANTE : "pode ter perfil"
    VOLUNTARIO ||--o{ VOLUNTARIO_PROJETO : "colabora"
    PROJETO ||--o{ VOLUNTARIO_PROJETO : "recebe voluntarios"
    PROJETO ||--o{ ATIVIDADE : "organiza"
    ATIVIDADE ||--o{ PARTICIPACAO : "registra"
    PARTICIPANTE ||--o{ PARTICIPACAO : "participa"
    ATIVIDADE ||--o{ ATIVIDADE_VOLUNTARIO : "precisa de apoio"
    VOLUNTARIO ||--o{ ATIVIDADE_VOLUNTARIO : "atua"
    PROJETO ||--o{ RESPONSABILIDADE_PROJETO : "tem responsaveis"
    PESSOA ||--o{ RESPONSABILIDADE_PROJETO : "assume responsabilidade"
    PROJETO ||--o{ CAMPANHA : "promove"
    CAMPANHA o|--o{ DOACAO : "pode receber"
    PESSOA o|--o{ DOACAO : "pode ser doadora"
```

## Entidades, atributos, chaves e cardinalidades

`PK` identifica a chave primária, `FK` a chave estrangeira e `UK` uma restrição de unicidade.

| Entidade | Atributos (tipo resumido) e chaves |
| --- | --- |
| **Pessoa** | `pessoa_id` (PK), `nome` (obrigatório), `email` (UK, opcional), `telefone` (opcional), `criado_em`. Cadastro comum que evita repetir dados de contato entre perfis. |
| **Voluntário** | `pessoa_id` (PK e FK para Pessoa), `inicio_voluntariado`, `fim_voluntariado` (opcional). Perfil opcional de uma pessoa. |
| **Participante** | `pessoa_id` (PK e FK para Pessoa), `cadastrado_em`, `observacoes` (opcional). Perfil opcional de uma pessoa. |
| **Projeto** | `projeto_id` (PK), `nome`, `descricao`, `status`, `inicio_em`, `fim_em` (opcional). |
| **Voluntário_Projeto** | (`voluntario_id`, `projeto_id`) (PK composta e FKs), `inicio_em`, `fim_em` (opcional), `funcao` (opcional). Entidade associativa do relacionamento N:N entre Voluntário e Projeto. |
| **Atividade** | `atividade_id` (PK), `projeto_id` (FK), `nome`, `descricao` (opcional), `inicio_em`, `fim_em` (opcional), `local` (opcional). |
| **Participação** | (`atividade_id`, `participante_id`) (PK composta e FKs), `inscrito_em`, `status`. Associativa entre Atividade e Participante, com dados próprios da inscrição. |
| **Atividade_Voluntário** | (`atividade_id`, `voluntario_id`) (PK composta e FKs), `atribuido_em`. Associativa N:N que registra quem apoia cada atividade. |
| **Responsabilidade_Projeto** | (`projeto_id`, `pessoa_id`, `tipo_responsabilidade`) (PK composta e FKs), `inicio_em`, `fim_em` (opcional). O tipo é `financeiro` ou `juridico`. |
| **Campanha** | `campanha_id` (PK), `projeto_id` (FK), `nome`, `descricao` (opcional), `inicio_em`, `fim_em` (opcional), `meta_valor` (opcional), `status`. |
| **Doação** | `doacao_id` (PK), `campanha_id` (FK opcional), `doador_pessoa_id` (FK opcional), `valor`, `recebida_em`, `forma`, `anonima`, `observacoes` (opcional). |

### Cardinalidades

- Pessoa para Voluntário e Pessoa para Participante: uma pessoa pode ter zero ou um registro de cada perfil; cada perfil pertence a exatamente uma pessoa.
- Voluntário para Projeto: N:N, resolvido por Voluntário_Projeto.
- Projeto para Atividade e Projeto para Campanha: 1:N; cada atividade e campanha pertence a um projeto.
- Participante para Atividade: N:N, resolvido por Participação, que registra inscrição e situação.
- Voluntário para Atividade: N:N, resolvido por Atividade_Voluntário.
- Pessoa para Projeto como responsável: N:N, resolvido por Responsabilidade_Projeto e discriminado por tipo.
- Campanha para Doação: uma campanha pode receber zero ou muitas doações; cada doação está ligada a zero ou uma campanha.
- Pessoa para Doação: uma pessoa pode estar associada a zero ou muitas doações; cada doação tem zero ou um doador identificado.

## Visão lógica normalizada

```text
PESSOA(pessoa_id PK, nome, email UK, telefone, criado_em)
VOLUNTARIO(pessoa_id PK/FK -> PESSOA, inicio_voluntariado, fim_voluntariado)
PARTICIPANTE(pessoa_id PK/FK -> PESSOA, cadastrado_em, observacoes)
PROJETO(projeto_id PK, nome, descricao, status, inicio_em, fim_em)
VOLUNTARIO_PROJETO(voluntario_id PK/FK -> VOLUNTARIO,
                   projeto_id PK/FK -> PROJETO, inicio_em, fim_em, funcao)
ATIVIDADE(atividade_id PK, projeto_id FK -> PROJETO, nome, descricao,
          inicio_em, fim_em, local)
PARTICIPACAO(atividade_id PK/FK -> ATIVIDADE,
             participante_id PK/FK -> PARTICIPANTE, inscrito_em, status)
ATIVIDADE_VOLUNTARIO(atividade_id PK/FK -> ATIVIDADE,
                     voluntario_id PK/FK -> VOLUNTARIO, atribuido_em)
RESPONSABILIDADE_PROJETO(projeto_id PK/FK -> PROJETO,
                         pessoa_id PK/FK -> PESSOA,
                         tipo_responsabilidade PK, inicio_em, fim_em)
CAMPANHA(campanha_id PK, projeto_id FK -> PROJETO, nome, descricao,
         inicio_em, fim_em, meta_valor, status)
DOACAO(doacao_id PK, campanha_id FK -> CAMPANHA NULL,
       doador_pessoa_id FK -> PESSOA NULL, valor, recebida_em, forma,
       anonima, observacoes)
```

## Normalização até a 3FN

- **1FN:** todos os campos guardam um único valor atômico. Telefones, funções, participantes e responsáveis não são listas em colunas; relações repetíveis usam tabelas associativas.
- **2FN:** tabelas associativas têm chaves compostas; seus atributos não-chave descrevem a associação inteira. Por exemplo, `status` depende do par atividade/participante, não apenas de uma das partes.
- **3FN:** atributos não-chave dependem da chave, da chave inteira e de nada além da chave. Nome e contato ficam em Pessoa, e não são copiados para os perfis, projetos ou doações. Dados de projeto não são repetidos em atividades ou campanhas. Não se armazenam dados derivados como total arrecadado, idade ou contagem de participantes.

## Considerações e suposições

- O DDL usa PostgreSQL e tipos `IDENTITY`, `BOOLEAN`, `TIMESTAMPTZ` e `NUMERIC`.
- Pessoa é o cadastro comum. Os perfis de voluntário e participante são opcionais e independentes; não há obrigação de possuir um dos perfis para ser responsável ou doador.
- Cada voluntário tem no máximo um registro de vínculo por projeto; `fim_em` vazio indica vínculo ainda vigente. O modelo não registra períodos repetidos de atuação do mesmo voluntário no mesmo projeto. Para isso, a chave de Voluntário_Projeto deve incluir uma data ou identificador próprio.
- A atribuição de voluntários a atividades é independente do vínculo com o projeto, portanto o esquema não exige que o voluntário já esteja associado à equipe do projeto daquela atividade.
- Cada atividade e campanha pertence a exatamente um projeto. Doações sem campanha são permitidas; não há atribuição direta de doação ao projeto fora de uma campanha.
- A responsabilidade é registrada por projeto e tipo. O modelo permite mais de uma pessoa do mesmo tipo no projeto e não exige que cada projeto tenha ambos os tipos.
- `email` é opcional e único quando informado. Não foram incluídos documentos pessoais, endereço ou dados bancários, pois não são necessários ao minimundo.
- A aplicação deve validar que os perfis e vínculos fazem sentido para a operação. O DDL assegura integridade referencial e restrições locais, mas não impõe regras temporais entre tabelas.
- Os exemplos de dados são inteiramente fictícios e devem ser executados uma única vez após o esquema, em uma base vazia.

## Execução

Requer PostgreSQL instalado e uma base de dados criada. No terminal, na raiz do repositório:

```bash
createdb ong_esperanca
psql -d ong_esperanca -f projeto-modelagem-banco-dados/esquema.sql
psql -d ong_esperanca -f projeto-modelagem-banco-dados/dados-exemplo.sql
```

Para inspecionar as tabelas, conecte-se com `psql -d ong_esperanca` e execute `\dt`. O conjunto de demonstração é opcional; não rode `dados-exemplo.sql` mais de uma vez na mesma base.

## Arquivos

- [`diagrama-der.svg`](diagrama-der.svg) — exportação vetorial legível do diagrama lógico.
- [`diagrama-der.png`](diagrama-der.png) — exportação raster em alta resolução para envio em plataformas acadêmicas.
- [`ONG-Esperanca-Modelo-ER-uma-folha.pdf`](ONG-Esperanca-Modelo-ER-uma-folha.pdf) — resumo de uma folha A3 para envio ou impressão.
- [`ONG-Esperanca-Modelagem-de-Banco-de-Dados.pdf`](ONG-Esperanca-Modelagem-de-Banco-de-Dados.pdf) — versão pronta para impressão e envio acadêmico.
- [`esquema.sql`](esquema.sql) — DDL das tabelas, chaves, restrições e índices.
- [`dados-exemplo.sql`](dados-exemplo.sql) — registros fictícios para explorar os relacionamentos.

