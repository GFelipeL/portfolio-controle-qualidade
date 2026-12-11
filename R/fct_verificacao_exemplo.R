# Exemplo de verificação: funções puras (sem Shiny, sem banco) -----------------------
# Padrão do projeto: cada verificação recebe um data.frame padronizado e devolve
# uma classificação por linha + ocorrências (erros/alertas). Limites são parâmetros.

#' Converte texto numérico em formato BR ou US ("1.234,56", "1,234.56", "12%")
parse_numero <- function(x) {
  x <- gsub("R\\$|%|\\s", "", as.character(x))
  br <- grepl(",", x) & (!grepl("\\.", x) | regexpr(",", x) > regexpr("\\.[^.]*$", x))
  x[br] <- gsub(",", ".", gsub(".", "", x[br], fixed = TRUE), fixed = TRUE)
  x[!br] <- gsub(",", "", x[!br])
  suppressWarnings(as.numeric(x))
}

#' Cria ocorrências em formato único
ocorrencia <- function(verificacao, severidade, linha, codigo, mensagem) {
  data.frame(verificacao, severidade, linha, codigo, mensagem, stringsAsFactors = FALSE)
}

#' Classifica a dispersão de cada amostra pelo coeficiente de variação (CV)
#' @param d data.frame com linha, codigo, cv (texto) e justificativa
#' @param limites faixas configuráveis (em %)
classificar_dispersao <- function(d, limites = c(baixa = 15, media = 30)) {
  cv <- parse_numero(d$cv)
  justificado <- !is.na(d$justificativa) & nzchar(trimws(d$justificativa))
  faixa <- ifelse(is.na(cv), "Inválido",
           ifelse(cv <= limites[["baixa"]], "Baixa",
           ifelse(cv <= limites[["media"]], "Média", "Alta")))
  situacao <- ifelse(faixa == "Alta", ifelse(justificado, "Justificado", "Não justificado"),
              ifelse(faixa == "Inválido", "Não verificável", "Aceitável"))
  data.frame(linha = d$linha, codigo = d$codigo, cv = cv, faixa = faixa, situacao = situacao,
             stringsAsFactors = FALSE)
}

#' Gera as ocorrências: alta sem justificativa = erro; justificada ou inválida = alerta
qc_dispersao <- function(cl) {
  V <- "Dispersão da amostra"
  e <- cl$situacao == "Não justificado"; a <- cl$situacao %in% c("Justificado", "Não verificável")
  rbind(
    if (any(e)) ocorrencia(V, "Erro", cl$linha[e], cl$codigo[e], "Dispersão alta sem justificativa."),
    if (any(a)) ocorrencia(V, "Alerta", cl$linha[a], cl$codigo[a], paste("Revisar:", cl$situacao[a]))
  )
}
