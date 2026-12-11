source("../../R/fct_verificacao_exemplo.R")

test_that("parse_numero aceita formatos BR, US e percentual", {
  expect_equal(parse_numero(c("1.234,56", "1,234.56", "12%", "abc")), c(1234.56, 1234.56, 12, NA))
})

test_that("classifica faixas nos limites e exige justificativa na dispersão alta", {
  d <- data.frame(linha = 1:5, codigo = paste0("I", 1:5), cv = c("15", "30", "30,01", "45", "x"),
                  justificativa = c("", "", "", "Mercado restrito", ""))
  cl <- classificar_dispersao(d)
  expect_equal(cl$faixa, c("Baixa", "Média", "Alta", "Alta", "Inválido"))
  expect_equal(cl$situacao, c("Aceitável", "Aceitável", "Não justificado", "Justificado", "Não verificável"))
  oc <- qc_dispersao(cl)
  expect_equal(sum(oc$severidade == "Erro"), 1)
  expect_equal(sum(oc$severidade == "Alerta"), 2)
})
