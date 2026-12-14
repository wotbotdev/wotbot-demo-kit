.PHONY: build check check-images

build:
	./build-images.sh

check:
	node --test tests/aimock-request-context.test.mjs
	python3 -m unittest discover -s tests -p 'test_*.py'
	python3 -m py_compile directory/*.py
	python3 scripts/check-release.py

check-images: build
	python3 scripts/check-release.py --images
