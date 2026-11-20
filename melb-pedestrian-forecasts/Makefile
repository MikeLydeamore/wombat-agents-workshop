.PHONY: all data model test report clean

all: data model

data:
	Rscript -e "source('R/ingest.R'); ingest_main()"

model: data
	Rscript -e "source('R/train.R'); train_main()"

test: data
	Rscript -e "testthat::test_dir('tests/testthat', stop_on_failure = TRUE)"

report: data
	Rscript -e "rmarkdown::render('reports/weekly_report.Rmd', params = list(sensor_id = 1), quiet = TRUE)"

clean:
	rm -rf data/processed reports/*.html
