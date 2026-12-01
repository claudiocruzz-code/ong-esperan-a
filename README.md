# ong-esperan-a-
Profissional focado em tecnologia e inovação, com experiência em análise de dados e resolução de problemas complexos.
## Arquivos do projeto

- `index.html` — página inicial, com apresentação da ONG, seção “Quem Somos” e contato.
- `cadastro.html` — formulário com campos de dados pessoais e validação HTML5.
- `style.css` — estilos e layout responsivo das páginas.
- `equipe.jpg` — imagem utilizada na seção “Quem Somos”.

## Como visualizar

1. Salve todos os arquivos na mesma pasta.
2. Coloque a imagem `equipe.jpg` nessa pasta.
3. Abra o arquivo `index.html` em um navegador.
4. Use o link “Cadastro” para acessar o formulário.

## Validação do formulário

O formulário utiliza validação nativa do HTML5. Telefone e CPF devem ter 11 números, e o CEP deve ter 8 números.

Os valores exibidos nos campos são exemplos fictícios. O CPF `22222222222` e o CEP `11111111` servem apenas como exemplos de formato e não são documentos válidos.

## Observação

## Projeto de modelagem de banco de dados

O portfólio também inclui uma modelagem relacional do minimundo da ONG Esperança, com voluntários, participantes, projetos sociais, atividades, campanhas, doações e responsáveis financeiros/jurídicos. O projeto documenta entidades, relacionamentos, suposições e normalização até a 3FN, além de fornecer o DER em Mermaid e SVG e DDL para PostgreSQL.

Consulte [`projeto-modelagem-banco-dados/README.md`](projeto-modelagem-banco-dados/README.md) para a documentação completa, baixe o [resumo em uma folha A3](projeto-modelagem-banco-dados/ONG-Esperanca-Modelo-ER-uma-folha.pdf) ou o [PDF completo](projeto-modelagem-banco-dados/ONG-Esperanca-Modelagem-de-Banco-de-Dados.pdf), ou abra o diagrama ER como [PNG](projeto-modelagem-banco-dados/diagrama-der.png) ou [SVG](projeto-modelagem-banco-dados/diagrama-der.svg). Para criar o esquema e carregar os registros demonstrativos fictícios, com PostgreSQL instalado, execute na raiz do repositório:

```bash
createdb ong_esperanca
psql -d ong_esperanca -f projeto-modelagem-banco-dados/esquema.sql
psql -d ong_esperanca -f projeto-modelagem-banco-dados/dados-exemplo.sql
```

O novo projeto é independente e não altera as páginas estáticas nem conecta o formulário existente a um banco de dados.
