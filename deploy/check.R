app <- source("app.R")$value
stopifnot(
  inherits(app, "shiny.appobj"),
  length(datasets) == 3L, all(vapply(datasets, NROW, integer(1)) > 0),
  length(go_data) == 3L, all(lengths(go_data) == 3L),
  all(vapply(do.call(c, go_data), NROW, integer(1)) > 0),
  requireNamespace("writexl"), requireNamespace("zip")
)

shiny::testServer(server, {
  session$setInputs(
    selected_drugs = names(DRUG_COLORS), event_types = names(EVENT_COLORS),
    fdr_threshold = 0.05, deltapsi_threshold = 0.1
  )
  stopifnot(identical(unname(vapply(significant_data(), nrow, integer(1))), c(1116L, 1081L, 1101L)))
  session$setInputs(event_types = "Exon")
  stopifnot(nrow(significant_data()[["Tubercidin"]]) == 387L)
})
