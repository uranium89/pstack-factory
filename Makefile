.PHONY: checks test dashboard queue summary clean install-to

checks:
	bash factory/checks.sh

test:
	python3 -m unittest discover -s tests -p "test_*.py" -v

dashboard:
	@echo "Starting dashboard at http://localhost:8000/dashboard.html ..."
	cd factory && python3 -m http.server 8000

queue:
	factory/bin/job queue

summary:
	factory/bin/job summary

install-to:
	@if [ -z "$(TARGET)" ]; then echo "Usage: make install-to TARGET=/path/to/repo" >&2; exit 1; fi
	./scripts/install-to.sh $(TARGET)

clean:
	rm -rf .pytest_cache __pycache__ tests/__pycache__ factory/bin/__pycache__
