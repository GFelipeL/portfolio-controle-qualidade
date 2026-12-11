# Exemplo de módulo Shiny: caixa recolhível com indicadores e tabela colorida --------

mod_verificacao_ui <- function(id) {
  ns <- shiny::NS(id)
  shiny::uiOutput(ns("painel"))
}

#' @param resultado reactive com a saída de classificar_dispersao()
mod_verificacao_server <- function(id, resultado) {
  shiny::moduleServer(id, function(input, output, session) {
    ns <- session$ns
    cores <- c(Baixa = "#DCFCE7", "Média" = "#FEF9C3", Alta = "#FEE2E2")

    output$painel <- shiny::renderUI({
      cl <- resultado(); shiny::req(cl)
      n <- function(s) sum(cl$situacao == s)
      bslib::accordion(
        open = TRUE,
        bslib::accordion_panel(
          "Dispersão da amostra", icon = shiny::icon("chart-simple"),
          bslib::layout_column_wrap(
            width = "200px",
            bslib::value_box("Aceitáveis", n("Aceitável"), theme = "success"),
            bslib::value_box("Justificados", n("Justificado"), theme = "warning"),
            bslib::value_box("Não justificados", n("Não justificado"), theme = "danger")
          ),
          reactable::reactableOutput(ns("tabela"))
        )
      )
    })

    output$tabela <- reactable::renderReactable({
      cl <- resultado(); shiny::req(cl)
      reactable::reactable(cl, searchable = TRUE, compact = TRUE, columns = list(
        cv = reactable::colDef("CV (%)", style = function(v, i) list(background = cores[[cl$faixa[i]]] %||% NA))
      ))
    })
  })
}

`%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a
