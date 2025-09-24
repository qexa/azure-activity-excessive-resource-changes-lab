.PHONY: help package

help:
	@echo "Common targets:"
	@echo "  package   - Build a release ZIP under dist/"

package:
	rm -rf dist && mkdir -p dist
	zip -r "dist/azure-activity-excessive-resource-changes-lab.zip" . -x "dist/*" ".git/*"
