# Controle de Qualidade de Planilhas de Preços

Aplicação web em **R + Shiny** para cadastro de informações de referência e
**controle de qualidade automatizado** de planilhas de resultados de preços.

> **Aviso (LGPD e confidencialidade)**
> Este repositório é compartilhado apenas como **histórico de estudo** pessoal.
> Ele **não contém dados, regras de negócio, metodologias, códigos-fonte nem
> funções** da instituição onde o trabalho foi desenvolvido. O conteúdo aqui é
> uma descrição geral da solução, sem qualquer informação pessoal, de clientes
> ou proprietária, em conformidade com a Lei Geral de Proteção de Dados
> (Lei nº 13.709/2018).
>
> O projeto foi desenvolvido durante meu **estágio no FGV IBRE**.

## Visão geral

O fluxo da aplicação segue quatro passos:

1. **Arquivos** – envio de uma ou mais planilhas `.xlsx`; o sistema localiza
   automaticamente a aba e a linha de cabeçalho e valida os campos obrigatórios.
2. **Compilação** – une os arquivos aprovados em uma única base e mostra uma prévia.
3. **Colunas e parâmetros** – sugestão automática de mapeamento de colunas,
   escolha de serviço/referência e parâmetros (tolerâncias, critérios de
   arredondamento etc.).
4. **Resultado** – indicadores, ocorrências (erros e alertas), painéis por
   verificação e relatório consolidado em Excel.

## Funcionalidades

- Cadastros administrativos com importação/exportação por planilha.
- Dezenas de verificações independentes de consistência, por exemplo:
  integridade dos dados, cobertura de listas, coerência estatística,
  dispersão de amostras, regras de ordenamento e equivalência,
  conversão de unidades e comparação entre referências.
- Painéis recolhíveis com filtros, tabelas coloridas por status e exportação.
- Arquitetura modular: cada verificação é um módulo isolado
  (lógica pura + interface), fácil de manter e testar.
- Suíte de testes automatizados e gerador de planilhas de teste.

## Tecnologias

- **R**, **Shiny**, **golem** (estrutura de pacote)
- **bslib** (interface), **reactable** (tabelas), **shinyjs**
- **readxl** / **writexl** (Excel)
- **DBI** com **PostgreSQL** ou **SQLite**
- **testthat** (testes)

## Código de exemplo

Exemplo genérico e autocontido do padrão usado no projeto (dados fictícios,
sem regras ou código da instituição):

```
app.R                                   # app de demonstração (Rscript app.R)
R/fct_verificacao_exemplo.R             # verificação como funções puras
R/mod_verificacao_exemplo.R             # módulo Shiny: caixa, indicadores e tabela
tests/testthat/test-verificacao_exemplo.R
```

Testes: `Rscript -e "testthat::test_dir('tests/testthat')"`

### Arquitetura do exemplo

```mermaid
flowchart LR
    A[Planilha / data.frame<br/>dados fictícios] --> B[parse_numero<br/>padroniza números BR/US/%]
    B --> C[classificar_dispersao<br/>faixa + situação por linha]
    C --> D[qc_dispersao<br/>ocorrências: Erro / Alerta]
    C --> E[mod_verificacao_server<br/>módulo Shiny]
    E --> F[Caixa recolhível<br/>indicadores + tabela colorida]
    D -.-> G[Relatório / testes]
```

| Camada | Arquivo | Responsabilidade |
| --- | --- | --- |
| Entrada | `app.R` | Monta o app e fornece os dados fictícios ao módulo |
| Lógica (pura) | `R/fct_verificacao_exemplo.R` | Padroniza valores, classifica cada linha e gera ocorrências. Não depende de Shiny nem de banco |
| Interface | `R/mod_verificacao_exemplo.R` | Módulo Shiny (`_ui` / `_server`) que recebe um `reactive` com o resultado e desenha a caixa |
| Testes | `tests/testthat/` | Testam a lógica pura isoladamente (limites, formatos, severidades) |

Princípios: **separação lógica × interface**, **funções puras e testáveis**,
**parâmetros configuráveis** (limites não fixos no código) e **um módulo por
verificação**, o que facilita adicionar novas regras sem alterar as existentes.

## Aprendizados

- Modelagem de regras de negócio como funções puras e testáveis.
- Organização de um app Shiny grande em módulos reutilizáveis.
- Validação e padronização de dados vindos de planilhas heterogêneas.
- Geração de evidências e relatórios para auditoria de qualidade.

---

Autor: **Guilherme Felipe**: estagiário no FGV IBRE.
