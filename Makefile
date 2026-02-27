IMAGE_NAME := jam7/centos7-m32
GIT_TAG := $(shell git describe --tags --always 2>/dev/null || echo latest)

.PHONY: build clean

build: Dockerfile
	docker build -t $(IMAGE_NAME):$(GIT_TAG) -t $(IMAGE_NAME):latest .

test: build
	docker run --rm $(IMAGE_NAME):latest sh -c '\
		set -e; \
		echo "gcc: $$(gcc --version | head -1)"; \
		ls /usr/lib/crt1.o /usr/lib/crti.o /usr/lib/crtn.o; \
		echo "int main(){return 0;}" | gcc -m32 -x c -o /dev/null -; \
		echo "int main(){return 0;}" | gcc -m32 -static -x c -o /dev/null -; \
		echo "int main(){return 0;}" | g++ -m32 -x c++ -o /dev/null -; \
		echo "all tests passed"'

push: build
	docker push $(IMAGE_NAME):$(GIT_TAG)
	docker push $(IMAGE_NAME):latest

clean:
	-docker rmi $(IMAGE_NAME):$(GIT_TAG)
	-docker rmi $(IMAGE_NAME):latest

.PHONY: build test push clean
