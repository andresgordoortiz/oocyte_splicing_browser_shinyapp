# Containerfile for Podman / Docker
# Builds an image with R 4.3.x and RStudio Server
# Installs system dependencies, sets up renv and installs required packages

FROM rocker/rstudio:4.3.0

ENV DEBIAN_FRONTEND=noninteractive

# Install system libraries commonly required by CRAN/Bioconductor packages
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    libxml2-dev \
    libcurl4-openssl-dev \
    libssl-dev \
    libgit2-dev \
    libfontconfig1-dev \
    libharfbuzz-dev \
    libfribidi-dev \
    libpango1.0-dev \
    libxt-dev \
    libpng-dev \
    libjpeg-dev \
    libtiff-dev \
    locales \
  && rm -rf /var/lib/apt/lists/*

# Create project directory and copy app
WORKDIR /home/rstudio/project
COPY . /home/rstudio/project
RUN chown -R rstudio:rstudio /home/rstudio/project

# Install packages directly using install.packages (bypassing renv initially)
RUN R -e "options(repos = c(CRAN = 'https://cran.rstudio.com')); \
    utils::install.packages(c('renv','jsonlite','BiocManager'), Ncpus = 2)"

# Install all CRAN packages needed by the app
RUN R -e "options(repos = c(CRAN = 'https://cran.rstudio.com')); \
    pkgs <- c('shiny','shinydashboard','shinyWidgets','shinyauthr','shinyjs','sodium', \
      'DT','dplyr','tidyr','readr','ggplot2','ggpubr','plotly','ggrepel','scales', \
      'viridis','gridExtra','patchwork','writexl','rsconnect'); \
    utils::install.packages(pkgs, Ncpus = 2)"

# Install Bioconductor packages
RUN R -e "BiocManager::install(c('ComplexHeatmap','circlize'), update = FALSE, ask = FALSE)"

# Now initialize renv and snapshot the installed packages
RUN R -e "setwd('/home/rstudio/project'); \
    renv::init(bare = TRUE); \
    renv::snapshot(prompt = FALSE, type = 'all');"

# Ensure proper permissions for rstudio user
RUN chown -R rstudio:rstudio /home/rstudio/project/renv.lock /home/rstudio/project

# Expose RStudio Server port
EXPOSE 8787

# Default command is provided by rocker/rstudio base image (runs rstudio server)

# NOTE: When running the container, map port 8787 and mount any external data if needed.
