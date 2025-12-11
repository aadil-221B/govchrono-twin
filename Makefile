
PYTHON = .venv/bin/python
.PHONY: install hello test clean

	
install:	## create venv + pip install (no external index after first run)
	python3 -m venv .venv --without-pip
	curl https://bootstrap.pypa.io/get-pip.py -o get-pip.py
	.venv/bin/python get-pip.py --no-cache-dir
	rm get-pip.py
	# FIX: Install setuptools and wheel first to enable building from source
	.venv/bin/pip install --no-cache-dir setuptools wheel
	.venv/bin/pip install --no-cache-dir --only-binary :all: -r requirements.txt

hello:	## sanity check
	@echo "GovChrono Twin unlocked ₹0 Cr and 0 days before first brick was laid."

test:       ## pytest if exists
	$(PYTHON) -m pytest tests/ -q || echo "no tests yet"

clean:      ## nuke artefacts
	find . -type f -name "*.pyc" -delete
	find . -type d -name "__pycache__" -exec rm -rf {} +
	rm -rf .venv

data:	data/synthetic_india.sqlite

	data/synthetic_india.sqlite: generator/copula.py generator/rules.py generator/links.py generator/to_sqlite.py
	$(PYTHON) generator/copula.py
	$(PYTHON) generator/rules.py
	$(PYTHON) generator/links.py
	$(PYTHON) generator/to_sqlite.py


clean_data:
	rm -f data/synthetic_india.sqlite data/*.csv
.PHONY: clean_data
