#!/bin/sh
# Rebuild everything from the raw files. Set paths in paths.local.yaml first.
set -e
cd "$(dirname "$0")"
python3 pipelines/us_mtf/rates.py
python3 pipelines/us_yrbs/rates.py
python3 analysis/combine.py
for s in us_mtf us_yrbs; do python3 analysis/change_table.py $s > /dev/null; python3 analysis/patterns.py $s > /dev/null; done
python3 pipelines/us_mtf/plot_mtf.py
python3 pipelines/us_mtf/plot_mtf_girls_boys.py > /dev/null
python3 -m pytest -q tests
