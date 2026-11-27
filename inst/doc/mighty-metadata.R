## ----include = FALSE----------------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>"
)

## ----setup, include = FALSE---------------------------------------------------
library(mighty.metadata)

## ----eval = FALSE-------------------------------------------------------------
# dir.create("specs")
# file.copy(
#   list.files(
#     system.file("examples", package = "mighty.metadata"),
#     full.names = TRUE
#   ),
#   "specs"
# )
# study <- mighty_study("specs")

## -----------------------------------------------------------------------------
path <- system.file("examples", "advs.yml", package = "mighty.metadata")
advs <- mighty_domain(path)
advs

## -----------------------------------------------------------------------------
mighty_domain(
  .data = list(
    id = "ADXX",
    label = "Example Dataset",
    class = "ADAM OTHER",
    structure = "One record per subject",
    keys = "USUBJID",
    columns = list(list(id = "USUBJID", label = "Unique Subject Identifier"))
  )
)

## -----------------------------------------------------------------------------
advs$keys

## -----------------------------------------------------------------------------
list_columns(advs)
list_parameters(advs)
list_rows(advs)

## -----------------------------------------------------------------------------
select_column(advs, id = "AVAL") |>
  str()

## -----------------------------------------------------------------------------
advs <- mighty_domain(path) |>
  add_column(
    id = "TRTA",
    label = "Actual Treatment",
    method = "ADSL.TRT01A",
    .pos = 5
  ) |>
  update_column(id = "AVAL", label = "Analysis Value (Numeric)") |>
  move_column(id = "PARAM", .pos = 3) |>
  remove_columns(id = "AVALC")

list_columns(advs)

## -----------------------------------------------------------------------------
validate(advs)

## ----error = TRUE-------------------------------------------------------------
try({
advs |> add_column(id = "AVAL", label = "Duplicate")
})

## ----error = TRUE-------------------------------------------------------------
try({
advs |> update_column(id = "AVAL", origin = "Calculated")
})

## -----------------------------------------------------------------------------
select_parameter(advs, id = "BMI") |>
  str()

## -----------------------------------------------------------------------------
advs <- advs |>
  add_parameter(
    id = "WSTCIR",
    label = "Waist Circumference (cm)",
    columns = list(
      list(id = "AVAL", method = "VS.VSSTRESN")
    )
  )

list_parameters(advs)

## -----------------------------------------------------------------------------
advs <- advs |>
  update_parameter(id = "WSTCIR", label = "Waist Circumference") |>
  remove_parameters(id = "BMIGRP")

list_parameters(advs)

## -----------------------------------------------------------------------------
select_row(advs, id = "BASELINE") |>
  str()

## -----------------------------------------------------------------------------
advs <- advs |>
  add_row(
    id = "LOCF",
    method = "Last observation carried forward",
    component = list(id = "locf", with = list(domain = "ADVS")),
    depends = "rows.BASELINE"
  ) |>
  update_row(id = "LOCF", method = "LOCF imputation for missing visits") |>
  move_row(id = "LOCF", .pos = 1)

list_rows(advs)

## -----------------------------------------------------------------------------
out <- tempfile(fileext = ".yml")
write_config(advs, path = out)

## -----------------------------------------------------------------------------
study_path <- system.file("examples", package = "mighty.metadata")
study <- mighty_study(study_path)
study

## -----------------------------------------------------------------------------
names(study)
study@study$study_id
study@mighty$repos

## -----------------------------------------------------------------------------
study |>
  filter_domains(prefix = "AD") |>
  names()

## -----------------------------------------------------------------------------
study$ADSL <- study$ADSL |>
  update_column(id = "SEX", is_core = TRUE) |>
  update_column(id = "RACE", is_core = TRUE)

study$ADAE[["usecore"]] <- TRUE

study <- study |>
  populate_core()

list_columns(study$ADAE)

## -----------------------------------------------------------------------------
# Before: SAFFL in ADVS references ADSL.SAFFL
select_column(study$ADVS, id = "SAFFL") |>
  str()

## -----------------------------------------------------------------------------
study <- study |> populate_sparse()

# After: origin set to Predecessor
select_column(study$ADVS, id = "SAFFL") |>
  str()

## -----------------------------------------------------------------------------
study <- mighty_study(study_path)

# Mark ADSL core variables
study$ADSL <- study$ADSL |>
  update_column(id = "SEX", is_core = TRUE) |>
  update_column(id = "RACE", is_core = TRUE)

# Mark consumer domains
study$ADAE[["usecore"]] <- TRUE

# Run the pipeline
study <- study |>
  populate_core() |>
  populate_sparse()

## -----------------------------------------------------------------------------
study <- mighty_study(study_path, populate = TRUE)

## -----------------------------------------------------------------------------
out <- tempfile()
dir.create(out)
write_config(study, path = out)
list.files(out)

## -----------------------------------------------------------------------------
study <- mighty_study(study_path)

study$ADVS <- study$ADVS |>
  update_column(
    id = "STUDYID",
    include = "{study_id == 'example_study'}"
  )

## -----------------------------------------------------------------------------
resolved <- resolve_includes(study)
list_columns(resolved$ADVS)

## -----------------------------------------------------------------------------
resolved <- resolve_includes(study, info = list(study_id = "other"))
list_columns(resolved$ADVS)

## -----------------------------------------------------------------------------
list_documents(study)

## -----------------------------------------------------------------------------
study <- study |>
  add_document(
    id = "PROTOCOL",
    title = "Study Protocol",
    doctype = "suppdoc",
    href = "./docs/protocol.pdf"
  )

list_documents(study)

## -----------------------------------------------------------------------------
study$ADSL <- study$ADSL |>
  update_column(id = "SAFFL", documents = list(list(id = "SAP", page = 12)))

## -----------------------------------------------------------------------------
check_document_references(study)

## -----------------------------------------------------------------------------
list_codelists(study)
select_codelist(study, id = "SEX") |>
  str()

## -----------------------------------------------------------------------------
study <- study |>
  extend_codelist_values(
    id = "LOC",
    code = "MY CUSTOM LOCATION",
    decode = "My Custom Location"
  )

list_codelists(study)

## ----error = TRUE-------------------------------------------------------------
try({
check_codelist_references(study)
})

## -----------------------------------------------------------------------------
study$ADVS <- study$ADVS |>
  add_column(
    id = "VSLOC",
    label = "Location of Vital Signs Measurement",
    codelist = "LOC"
  )

check_codelist_references(study)

## -----------------------------------------------------------------------------
create_md_table(study)

## -----------------------------------------------------------------------------
create_md_col(study)

## -----------------------------------------------------------------------------
create_md_param(study)

## -----------------------------------------------------------------------------
create_md_values(study)

## -----------------------------------------------------------------------------
md_col <- mighty_study(study_path, populate = TRUE) |>
  resolve_includes() |>
  resolve_subsets() |>
  create_md_col()

md_col

