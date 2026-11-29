FROM rocker/r-ver:4.6.1@sha256:bafb3b9a72791eeeb810f0bc0472e74c7f4939b20b46c96cb7ebc6838b6a25ef

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        cmake curl libuv1-dev libx11-dev pandoc \
    && rm -rf /var/lib/apt/lists/*

RUN R -e "install.packages('renv', repos = 'https://cloud.r-project.org')"

WORKDIR /work
COPY renv.lock renv.lock
COPY .Rprofile DESCRIPTION ./
COPY renv/activate.R renv/activate.R
COPY renv/settings.json renv/settings.json

RUN R -e "renv::restore(prompt = FALSE)"

COPY . .

CMD ["Rscript", "-e", "source('run_pipeline.R'); testthat::test_dir('tests/testthat', stop_on_failure = TRUE)"]
