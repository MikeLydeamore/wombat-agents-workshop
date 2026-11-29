.PHONY: all data model test report clean format style lint hooks verify

all: data model

data:
	Rscript -e "source('R/ingest.R'); ingest_main()"

model: data
	Rscript -e "source('R/train.R'); train_main()"

test:
	Rscript scripts/test.R

report: data
	Rscript -e "rmarkdown::render('reports/weekly_report.Rmd', params = list(sensor_id = 1), quiet = TRUE)"

format:
	sh scripts/check-air.sh
	air format --no-configuration R tests scripts run_pipeline.R

style:
	sh scripts/check-air.sh
	air format --no-configuration --check R tests scripts run_pipeline.R

lint:
	Rscript --vanilla scripts/check-source.R

hooks:
	sh scripts/install-hooks.sh

verify:
	Rscript scripts/verify.R

clean:
	rm -rf data/processed reports/*.html
