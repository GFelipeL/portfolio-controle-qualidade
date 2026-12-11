
library(shiny)
source("R/fct_verificacao_exemplo.R")
source("R/mod_verificacao_exemplo.R")

dados_ficticios <- data.frame(
  linha = 1:6, codigo = sprintf("ITEM%02d", 1:6),
  cv = c("8,5", "15", "22%", "31", "48,2", "abc"),
  justificativa = c("", "", "", "", "Poucos fornecedores", "")
)

ui <- bslib::page_fluid(
  theme = bslib::bs_theme(version = 5),
  h3("Controle de qualidade: exemplo"),
  mod_verificacao_ui("disp")
)

server <- function(input, output, session) {
  mod_verificacao_server("disp", reactive(classificar_dispersao(dados_ficticios)))
}

shinyApp(ui, server)
