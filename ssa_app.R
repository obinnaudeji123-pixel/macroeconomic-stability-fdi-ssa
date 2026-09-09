# ============================================================
# MACROECONOMIC STABILITY AND FDI IN SUB-SAHARAN AFRICA — DASHBOARD
# ============================================================
#
# HOW TO RUN:
# 1. Open macroeconomic-stability-fdi-ssa.Rproj
# 2. Run run_analysis.R first if outputs have not yet been created
# 3. Open ssa_app.R
# 4. Click "Run App"
#
# The dashboard reads the existing processed dataset and
# regression table. It does not replace the analysis scripts.
# ============================================================

required_packages <- c(
  "shiny",
  "bslib",
  "bsicons",
  "tidyverse",
  "DT",
  "htmltools"
)

missing_packages <- required_packages[
  !required_packages %in% rownames(installed.packages())
]

if (length(missing_packages) > 0) {
  install.packages(missing_packages, repos = "https://cloud.r-project.org")
}

library(shiny)
library(bslib)
library(tidyverse)
library(DT)
library(htmltools)


# 1. CHECK REQUIRED OUTPUTS -------------------------------------

panel_file <- "outputs/processed_data/ssa_panel_dataset.csv"
table_file <- "outputs/tables/regression_results.html"
robustness_file <- "outputs/tables/ihs_robustness_results.html"

if (!file.exists(panel_file)) {
  stop(
    paste0(
      "The processed panel dataset is missing.\n",
      "Open run_analysis.R and click Source before launching the app.\n",
      "Expected file: ", panel_file
    )
  )
}

if (!file.exists(table_file)) {
  warning(
    "The formatted regression table is missing. Run run_analysis.R before launching the app."
  )
}

# Serve the standalone regression table as an iframe resource. This avoids
# inserting a complete HTML document inside the dashboard's HTML document.
shiny::addResourcePath(
  "table-assets",
  normalizePath("outputs/tables", mustWork = TRUE)
)

panel_data <- read_csv(
  panel_file,
  show_col_types = FALSE
)

required_columns <- c(
  "country",
  "iso3",
  "year",
  "fdi_pc",
  "inflation",
  "exrate",
  "trade_open",
  "gdp_pc"
)

missing_columns <- setdiff(required_columns, names(panel_data))

if (length(missing_columns) > 0) {
  stop(
    paste(
      "The processed dataset is missing these columns:",
      paste(missing_columns, collapse = ", ")
    )
  )
}


# 2. DASHBOARD SUMMARY VALUES -----------------------------------

country_count <- panel_data |>
  filter(!is.na(iso3)) |>
  summarise(n = n_distinct(iso3)) |>
  pull(n)

year_min <- min(panel_data$year, na.rm = TRUE)
year_max <- max(panel_data$year, na.rm = TRUE)

observation_count <- nrow(panel_data)

country_choices <- panel_data |>
  distinct(country, iso3) |>
  filter(!is.na(country), !is.na(iso3)) |>
  arrange(country) |>
  mutate(label = paste0(country, " (", iso3, ")"))

country_choice_vector <- setNames(
  country_choices$iso3,
  country_choices$label
)


# 3. USER INTERFACE ---------------------------------------------

ui <- page_navbar(
  title = "Macroeconomic Stability and FDI in Sub-Saharan Africa",
  theme = bs_theme(
    version = 5,
    bootswatch = "flatly"
  ),

  nav_panel(
    "Overview",

    layout_columns(
      value_box(
        title = "Countries",
        value = country_count,
        showcase = bsicons::bs_icon("globe")
      ),
      value_box(
        title = "Period",
        value = paste0(year_min, "–", year_max),
        showcase = bsicons::bs_icon("calendar3")
      ),
      value_box(
        title = "Panel observations",
        value = format(observation_count, big.mark = ","),
        showcase = bsicons::bs_icon("table")
      ),
      value_box(
        title = "Econometric model",
        value = "Two-way fixed effects",
        showcase = bsicons::bs_icon("graph-up")
      )
    ),

    card(
      card_header("Research question"),
      p(
        "How does macroeconomic stability, measured through inflation and ",
        "exchange-rate volatility, relate to foreign direct investment ",
        "per capita across Sub-Saharan Africa?"
      )
    ),

    layout_columns(
      card(
        card_header("Methodology"),
        tags$ul(
          tags$li("Country fixed effects"),
          tags$li("Year fixed effects"),
          tags$li("Standard errors clustered by country"),
          tags$li("Dependent variable: log(1 + FDI per capita), defined where FDI per capita is greater than -1"),
          tags$li("Alternative volatility measures: absolute annual change, five-year range and five-year standard deviation")
        )
      ),

      card(
        card_header("Data"),
        tags$ul(
          tags$li("World Bank World Development Indicators"),
          tags$li("Foreign direct investment"),
          tags$li("Inflation"),
          tags$li("Official exchange rate"),
          tags$li("GDP per capita"),
          tags$li("Trade openness")
        )
      )
    ),

    card(
      card_header("How this dashboard relates to the code"),
      p(
        "The dashboard is a presentation layer. The full data-cleaning, ",
        "variable-construction, regression and visualisation scripts remain ",
        "available in the repository and can still be run independently through ",
        "run_analysis.R."
      )
    )
  ),

  nav_panel(
    "Regression Results",

    card(
      card_header("Fixed-effects regression table"),

      if (file.exists(table_file)) {
        tags$iframe(
          src = "table-assets/regression_results.html",
          title = "Fixed-effects regression results",
          style = paste(
            "width: 100%;",
            "height: 1120px;",
            "border: 0;",
            "background: white;"
          )
        )
      } else {
        div(
          class = "alert alert-warning",
          "The formatted regression table has not yet been generated. Run run_analysis.R first."
        )
      }
    ),

    card(
      card_header("Interpretation guide"),
      tags$ul(
        tags$li(
          "The dependent variable is log(1 + FDI per capita), defined for observations where FDI per capita is greater than -1."
        ),
        tags$li("Coefficients show conditional associations, not causal effects."),
        tags$li("Standard errors appear in parentheses."),
        tags$li("*** p < 0.01, ** p < 0.05, * p < 0.10."),
        tags$li("Country and year fixed effects are included."),
        tags$li("Standard errors are clustered at the country level."),
        tags$li(
          "IHS/asinh(FDI per capita) is a separate robustness check. ",
          "The negative exchange-rate association remains statistically significant ",
          "on the common sample, but loses conventional significance when IHS ",
          "retains additional observations. Full-sample coefficient comparisons ",
          "therefore reflect both transformation and sample composition."
        )
      ),
      if (file.exists(robustness_file)) {
        tags$a(
          href = "table-assets/ihs_robustness_results.html",
          target = "_blank",
          rel = "noopener",
          "Open the saved IHS robustness and common-sample report"
        )
      } else {
        p(
          "To generate the separate IHS report, run ",
          tags$code("Rscript --vanilla diagnostics/compare_log1p_vs_ihs.R"),
          " from the project root."
        )
      }
    )
  ),

  nav_panel(
    "Country Explorer",

    layout_sidebar(
      sidebar = sidebar(
        selectInput(
          inputId = "country",
          label = "Choose a country",
          choices = country_choice_vector,
          selected = if ("NGA" %in% country_choices$iso3) "NGA" else country_choices$iso3[1]
        ),

        selectInput(
          inputId = "variable",
          label = "Choose a variable",
          choices = c(
            "FDI per capita (current US$)" = "fdi_pc",
            "Inflation (annual percentage rate)" = "inflation",
            "Official exchange rate (LCU per US$, period average)" = "exrate",
            "Trade openness (% of GDP)" = "trade_open",
            "GDP per capita (constant 2015 US$)" = "gdp_pc"
          ),
          selected = "fdi_pc"
        ),

        sliderInput(
          inputId = "years",
          label = "Year range",
          min = year_min,
          max = year_max,
          value = c(year_min, year_max),
          step = 1,
          sep = ""
        )
      ),

      card(
        card_header(textOutput("chart_title")),
        plotOutput(
          outputId = "country_chart",
          height = "520px"
        )
      ),

      card(
        card_header("Selected country data"),
        DTOutput("country_table")
      )
    )
  ),

  nav_panel(
    "Downloads",

    layout_columns(
      card(
        card_header("Processed panel dataset"),
        p("Download the country-year panel dataset used by the project."),
        downloadButton(
          outputId = "download_panel",
          label = "Download dataset"
        )
      ),

      card(
        card_header("Regression table"),
        p("Download the formatted HTML regression table."),
        downloadButton(
          outputId = "download_table",
          label = "Download table"
        )
      )
    )
  )
)


# 4. SERVER LOGIC -----------------------------------------------

server <- function(input, output, session) {

  selected_country_data <- reactive({
    panel_data |>
      filter(
        iso3 == input$country,
        year >= input$years[1],
        year <= input$years[2]
      ) |>
      arrange(year)
  })

  variable_labels <- c(
    "fdi_pc" = "FDI per capita (current US$)",
    "inflation" = "Inflation (annual percentage rate)",
    "exrate" = "Official exchange rate (LCU per US$, period average)",
    "trade_open" = "Trade openness (% of GDP)",
    "gdp_pc" = "GDP per capita (constant 2015 US$)"
  )

  output$chart_title <- renderText({
    selected_country <- country_choices |>
      filter(iso3 == input$country) |>
      pull(country)

    paste0(
      selected_country,
      ": ",
      variable_labels[[input$variable]],
      " over time"
    )
  })

  output$country_chart <- renderPlot({
    chart_data <- selected_country_data()

    validate(
      need(nrow(chart_data) > 0, "No observations are available for this selection.")
    )

    ggplot(
      chart_data,
      aes(
        x = year,
        y = .data[[input$variable]]
      )
    ) +
      geom_line(
        linewidth = 0.9,
        na.rm = TRUE
      ) +
      geom_point(
        size = 2,
        na.rm = TRUE
      ) +
      labs(
        x = "Year",
        y = variable_labels[[input$variable]]
      ) +
      theme_minimal(base_size = 14) +
      theme(
        panel.grid.minor = element_blank(),
        plot.margin = margin(12, 12, 12, 12)
      )
  })

  output$country_table <- renderDT({
    selected_country_data() |>
      select(
        Year = year,
        `FDI per capita (current US$)` = fdi_pc,
        `Inflation (annual percentage rate)` = inflation,
        `Official exchange rate (LCU per US$, period average)` = exrate,
        `Trade openness (% of GDP)` = trade_open,
        `GDP per capita (constant 2015 US$)` = gdp_pc
      ) |>
      datatable(
        rownames = FALSE,
        options = list(
          pageLength = 10,
          scrollX = TRUE
        )
      ) |>
      formatRound(
        columns = c(
          "FDI per capita (current US$)",
          "Inflation (annual percentage rate)",
          "Official exchange rate (LCU per US$, period average)",
          "Trade openness (% of GDP)",
          "GDP per capita (constant 2015 US$)"
        ),
        digits = 3
      )
  })

  output$download_panel <- downloadHandler(
    filename = function() {
      "ssa_panel_dataset.csv"
    },
    content = function(file) {
      file.copy(panel_file, file)
    }
  )

  output$download_table <- downloadHandler(
    filename = function() {
      "regression_results.html"
    },
    content = function(file) {
      if (!file.exists(table_file)) {
        stop("Regression table has not yet been generated.")
      }

      file.copy(table_file, file)
    }
  )
}


# 5. RETURN THE SHINY APP ---------------------------------------

shinyApp(
  ui = ui,
  server = server
)
