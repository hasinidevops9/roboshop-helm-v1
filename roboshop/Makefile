default:
	rm -f *.tgz index.yaml
	helm package .
	@for f in *.tgz; do \
		if aws s3api head-object --bucket rdbh3-helm --key "$$f" >/dev/null 2>&1; then \
			echo "Error: $$f already exists in s3://rdbh3-helm/" >&2; \
			exit 1; \
		fi; \
		aws s3 cp "$$f" s3://rdbh3-helm/; \
	done
	cp roboshop*.tgz roboshop.tgz
	aws s3 rm s3://rdbh3-helm/roboshop.tgz
	aws s3 cp roboshop.tgz s3://rdbh3-helm/
	aws s3 cp s3://rdbh3-helm/index.yaml .
	helm repo index . --url s3://rdbh3-helm/ --merge index.yaml
	aws s3 cp index.yaml s3://rdbh3-helm/index.yaml

