packages <- c("shiny","jsonlite")
install.packages(setdiff(packages, rownames(installed.packages())))  

library(shiny)
library(jsonlite)

produits <- c("P1","P2","P3")
juges    <- c("A","B","C","D")

init <- expand.grid(Produit = produits, Juge = juges)
init$y <- c(12,12,13, 12.1,11.9,12, 12,12.1,11.0, 12,12,12)

ui <- fluidPage(

  tags$head(
    tags$script(src = "https://d3js.org/d3.v7.min.js"),
    tags$style(HTML('
      /* ── Polices ── */
      @import url("https://fonts.googleapis.com/css2?family=Inclusive+Sans&family=Atkinson+Hyperlegible+Next:wght@400;600;700&display=swap");

      body {
        font-family: "Inclusive Sans", system-ui, sans-serif;
        background-color: #F7F8FA;
        color: #4A5A6A;
        margin: 0;
        padding: 0;
      }

      /* ── En-tête ── */
      .app-header {
        background: #FFFFFF;
        border-bottom: 1px solid #E2E6EA;
        padding: 16px 28px;
        box-shadow: 0 1px 3px rgba(28,43,58,0.08);
        margin-bottom: 24px;
      }

      .app-header h1 {
        font-family: "Atkinson Hyperlegible Next", system-ui, sans-serif;
        font-size: 1.4rem;
        font-weight: 700;
        color: #1C2B3A;
        margin: 0;
      }

      .app-header p {
        font-size: 13px;
        color: #7A8A9A;
        margin: 4px 0 0 0;
      }

      /* ── Conteneur principal ── */
      .main-container {
        padding: 0 24px 24px 24px;
        max-width: 960px;
        margin: 0 auto;
      }

      /* ── Graphique ── */
      .plot-card {
        background: #FFFFFF;
        border: 1px solid #E2E6EA;
        border-radius: 8px;
        box-shadow: 0 1px 3px rgba(28,43,58,0.08);
        padding: 16px;
      }

      .plot-hint {
        font-size: 12px;
        color: #7A8A9A;
        margin-top: 8px;
        text-align: center;
      }

      /* ── Panneau des résultats ── */
      .results-panel {
        display: flex;
        flex-direction: column;
        gap: 12px;
      }

      .result-card {
        background: #FFFFFF;
        border: 1px solid #E2E6EA;
        border-radius: 8px;
        box-shadow: 0 1px 3px rgba(28,43,58,0.08);
        padding: 12px 16px;
      }

      .result-card h4 {
        font-family: "Atkinson Hyperlegible Next", system-ui, sans-serif;
        font-size: 13px;
        font-weight: 600;
        color: #4A5A6A;
        text-transform: uppercase;
        letter-spacing: 0.04em;
        margin: 0 0 6px 0;
      }

      /* Couleur par paramètre */
      /* Coefficients : tons neutres distincts des couleurs des juges */
      .result-card.mu    { border-left: 3px solid #44546A; }
      .result-card.alpha { border-left: 3px solid #7B3F9E; }
      .result-card.beta  { border-left: 3px solid #C0392B; }
      .result-card.gamma { border-left: 3px solid #117A65; }

      .result-card h4.mu    { color: #44546A; }
      .result-card h4.alpha { color: #7B3F9E; }
      .result-card h4.beta  { color: #C0392B; }
      .result-card h4.gamma { color: #117A65; }

      /* ── Verbatim ── */
      pre.shiny-text-output {
        font-family: "Fira Code", "Courier New", monospace !important;
        font-size: 12px !important;
        background: #F0F2F5 !important;
        border: 1px solid #E2E6EA !important;
        border-radius: 4px !important;
        padding: 8px 10px !important;
        margin: 0 !important;
        color: #1C2B3A !important;
        white-space: pre-wrap !important;
      }

      /* ── Layout ── */
      .content-row {
        display: flex;
        gap: 20px;
        align-items: flex-start;
        flex-wrap: wrap;
      }

      .col-plot   { flex: 0 0 auto; }
      .col-values { flex: 1 1 260px; }
    '))
  ),

  # En-tête
  tags$div(class = "app-header",
    tags$h1("Visualisation des effets en ANOVA avec interaction"),
    tags$p("Faites glisser les points pour modifier les données et observer l'effet sur les paramètres du modèle.")
  ),

  tags$div(class = "main-container",
    tags$div(class = "content-row",

      # Graphique D3
      tags$div(class = "col-plot",
        tags$div(class = "plot-card",
          tags$div(id = "plot", style = "width:420px; height:480px;"),
          tags$p(class = "plot-hint",
            tags$span("✦", style = "color:#0072B2;"), " Glissez les points verticalement pour modifier les valeurs"
          )
        )
      ),

      # Résultats
      tags$div(class = "col-values",
        tags$div(class = "results-panel",

          tags$div(class = "result-card mu",
            tags$h4(class = "mu", "μ — Moyenne générale"),
            verbatimTextOutput("mu")
          ),

          tags$div(class = "result-card alpha",
            tags$h4(class = "alpha", "α — Effets produits"),
            verbatimTextOutput("alpha")
          ),

          tags$div(class = "result-card beta",
            tags$h4(class = "beta", "β — Effets juges"),
            verbatimTextOutput("beta")
          ),

          tags$div(class = "result-card gamma",
            tags$h4(class = "gamma", "γ — Interactions"),
            verbatimTextOutput("gamma")
          )
        )
      )
    )
  ),

  tags$script(HTML('

var produits = ["P1","P2","P3"];
var juges    = ["A","B","C","D"];

var colors = {
  A: "#0072B2",
  B: "#E69F00",
  C: "#009E73",
  D: "#D55E00"
};

var data = [
  {Produit:"P1",Juge:"A",y:12.2},{Produit:"P2",Juge:"A",y:12.2},{Produit:"P3",Juge:"A",y:11.9},
  {Produit:"P1",Juge:"B",y:12.1},{Produit:"P2",Juge:"B",y:11.8},{Produit:"P3",Juge:"B",y:12.1},
  {Produit:"P1",Juge:"C",y:11.9},{Produit:"P2",Juge:"C",y:12.1},{Produit:"P3",Juge:"C",y:12},
  {Produit:"P1",Juge:"D",y:12.0},{Produit:"P2",Juge:"D",y:12.0},{Produit:"P3",Juge:"D",y:11.8}
];

var margin = {top: 30, right: 30, bottom: 40, left: 55};
var width  = 420 - margin.left - margin.right;
var height = 480 - margin.top  - margin.bottom;

var svg = d3.select("#plot")
  .append("svg")
  .attr("width",  420)
  .attr("height", 480)
  .append("g")
  .attr("transform", "translate(" + margin.left + "," + margin.top + ")");

var x = d3.scalePoint()
  .domain(produits)
  .range([0, width])
  .padding(0.5);

var y = d3.scaleLinear()
  .domain([5, 18])
  .range([height, 0]);

// Axes
svg.append("g")
  .attr("transform", "translate(0," + height + ")")
  .call(d3.axisBottom(x).tickSize(0))
  .call(g => g.select(".domain").attr("stroke", "#E2E6EA"))
  .call(g => g.selectAll("text")
    .style("font-size", "13px")
    .style("font-family", "Inclusive Sans, sans-serif")
    .style("fill", "#4A5A6A"));

svg.append("g")
  .call(d3.axisLeft(y).ticks(6).tickSize(-width))
  .call(g => g.select(".domain").remove())
  .call(g => g.selectAll(".tick line")
    .attr("stroke", "#E2E6EA")
    .attr("stroke-dasharray", "3,3"))
  .call(g => g.selectAll("text")
    .style("font-size", "11px")
    .style("font-family", "Inclusive Sans, sans-serif")
    .style("fill", "#7A8A9A"));

// Légende
var legend = svg.append("g")
  .attr("transform", "translate(" + (width - 70) + ", 10)");

juges.forEach(function(j, i) {
  var yy = i * 22;

  legend.append("line")
    .attr("x1", 0).attr("x2", 18)
    .attr("y1", yy).attr("y2", yy)
    .attr("stroke", colors[j])
    .attr("stroke-width", 2.5);

  legend.append("circle")
    .attr("cx", 9).attr("cy", yy).attr("r", 4)
    .attr("fill", colors[j]);

  legend.append("text")
    .attr("x", 24).attr("y", yy + 4)
    .text("Juge " + j)
    .style("font-size", "11px")
    .style("font-family", "Inclusive Sans, sans-serif")
    .style("fill", "#4A5A6A");
});

function draw() {
  svg.selectAll(".line-path").remove();
  svg.selectAll(".data-point").remove();

  juges.forEach(function(j) {
    var subset = data
      .filter(d => d.Juge === j)
      .sort((a, b) => produits.indexOf(a.Produit) - produits.indexOf(b.Produit));

    var line = d3.line()
      .x(d => x(d.Produit))
      .y(d => y(d.y))
      

    svg.append("path")
      .datum(subset)
      .attr("class", "line-path")
      .attr("fill", "none")
      .attr("stroke", colors[j])
      .attr("stroke-width", 2)
      .attr("opacity", 0.7)
      .attr("d", line);

    svg.selectAll(".pt" + j)
      .data(subset)
      .enter()
      .append("circle")
      .attr("class", "data-point pt" + j)
      .attr("cx", d => x(d.Produit))
      .attr("cy", d => y(d.y))
      .attr("r", 7)
      .attr("fill", colors[j])
      .attr("stroke", "#FFFFFF")
      .attr("stroke-width", 1.5)
      .style("cursor", "ns-resize")
      .call(
        d3.drag()
          .on("drag", function(event, d) {
            const [, ypos] = d3.pointer(event, svg.node());
            var yy = Math.max(5, Math.min(18, y.invert(ypos)));
            d.y = yy;

            d3.select(this).attr("cy", y(yy));

            var juge = d.Juge;
            var sub  = data
              .filter(d => d.Juge === juge)
              .sort((a, b) => produits.indexOf(a.Produit) - produits.indexOf(b.Produit));

            var ln = d3.line()
              .x(d => x(d.Produit))
              .y(d => y(d.y))
              

            svg.selectAll("path.line-path")
              .filter(function() {
                var dd = d3.select(this).datum();
                return dd && dd[0] && dd[0].Juge === juge;
              })
              .attr("d", ln(sub));

            Shiny.setInputValue("data", JSON.stringify(data), {priority: "event"});
          })
      );
  });
}

draw();

  '))
)

server <- function(input, output, session) {

  dat0 <- data.frame(
    Produit = rep(produits, each = 4),
    Juge    = rep(juges, times = 3),
    y = c(12.0,12.1,11.9,12.0, 12.0,12.1,11.9,12.0, 12.0,12.1,11.9,12.0)
  )

  vals <- reactiveVal(dat0)

  observeEvent(input$data, {
    vals(fromJSON(input$data))
  })

  observe({
    dat <- vals()
    mu    <- mean(dat$y)
    alpha <- tapply(dat$y, dat$Produit, mean) - mu
    beta  <- tapply(dat$y, dat$Juge,    mean) - mu

    moy_i <- tapply(dat$y, dat$Produit, mean)
    moy_j <- tapply(dat$y, dat$Juge,    mean)

    gamma <- matrix(0,
      nrow = length(produits), ncol = length(juges),
      dimnames = list(produits, juges)
    )
    for (i in produits)
      for (j in juges)
        gamma[i,j] <- dat$y[dat$Produit==i & dat$Juge==j] - moy_i[i] - moy_j[j] + mu

    output$mu    <- renderPrint(round(mu, 1))
    output$alpha <- renderPrint(round(alpha, 1))
    output$beta  <- renderPrint(round(beta, 1))
    output$gamma <- renderPrint(round(gamma, 1))
  })
}

shinyApp(ui, server)
