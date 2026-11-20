.PHONY: all data model test report clean format style lint hooks verify

all: data model

data:
	Rscript -e "source('R/ingest.R'); ingest_main()"

model: data
	Rscript -e "source('R/train.R'); train_main()"

test: data
	Rscript -e "testthat::test_dir('tests/testthat', stop_on_failure = TRUE)"

report: data
	Rscript -e "rmarkdown::render('reports/weekly_report.Rmd', params = list(sensor_id = 1), quiet = TRUE)"

format:
	sh scripts/check-air.sh
	air format --no-configuration R tests scripts

style:
	sh scripts/check-air.sh
	air format --no-configuration --check R tests scripts

lint:
	Rscript --vanilla scripts/check-source.R

hooks:
	sh scripts/install-hooks.sh

verify: style lint model test report

clean:
	rm -rf data/processed reports/*.html
