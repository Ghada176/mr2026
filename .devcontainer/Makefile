# Check if the environment variables are set
$(if $(PROJECT_NAME),,$(error The environment variable PROJECT_NAME is not set!))
$(if $(DOCKER_PREFIX),,$(error The environment variable DOCKER_PREFIX is not set!))
$(if $(DOCKER_OWNER),,$(error The environment variable DOCKER_OWNER is not set!))
$(if $(ROS_DISTRO),,$(error The environment variable ROS_DISTRO is not set!))
$(if $(GZ_VERSION),,$(error The environment variable GZ_VERSION is not set!))


PROJECT_ROOT = $(shell pwd)
SHELL = /usr/bin/env bash
DOCKER_IMAGE_BASE=$(DOCKER_PREFIX)-$(ROS_DISTRO)

all: help

help:
	@echo ""
	@echo "   Help Menu"
	@echo ""
	@echo "   make base       - builds the base image used by the devcontainer"
	@echo "   make attach     - attaches the bash to the devcontainer"
	@echo "   make containers - lists containers nicly formated"
	@echo "   make remove     - removes project related containers"
	@echo "   make rmi        - removes project related images"
	@echo "   make push       - pushes the base container to the container registry"
	@echo "   make pull       - pull the base container form the container registry"
	@echo ""
	@echo "   more"
	@echo ""
	@echo "   docker login -u ${DOCKER_OWNER}   - login to dockerhub"
	@echo "   docker login registry.it.tuwien.ac.at -u USERNAME"
	@echo "   docker image prune      - deletes all unlinked images"
	@echo "   docker system prune -a  - removes unused containers, networks, images, and cache"
	@echo "   docker system df        - docker disk usage"
	@echo ""


attach:
	@docker exec -it -e TERM=xterm-256color -w $(PROJECT_ROOT) $(PROJECT_NAME) bash

base:
	@docker build --rm -t ${DOCKER_OWNER}/${DOCKER_IMAGE_BASE}  -f Dockerfile-base  --build-arg GZ_VERSION=${GZ_VERSION} --build-arg ROS_DISTRO=${ROS_DISTRO} .

base-no-cache:
	@docker build --no-cache --rm -t ${DOCKER_OWNER}/${DOCKER_IMAGE_BASE}  -f Dockerfile-base  --build-arg GZ_VERSION=${GZ_VERSION} --build-arg ROS_DISTRO=${ROS_DISTRO} .

push:
	@docker push $(DOCKER_OWNER)/$(DOCKER_IMAGE_BASE)

pull:
	@docker push $(DOCKER_OWNER)/$(DOCKER_IMAGE_BASE)

containers:
	@docker ps -a  --format "table {{.Names}}\t{{.ID}}\t{{.Status}}"
	
remove:
	@docker stop $(PROJECT_NAME); docker rm $(PROJECT_NAME)

rmi:
	@docker image rm -f $$(docker images -a -q --filter "reference=*$(PROJECT_NAME)*")
	
prune:
	docker image prune

build-run:
	@docker build -f Dockerfile -t ${PROJECT_NAME} \
      		--build-arg DOCKER_OWNER=${DOCKER_OWNER} \
      		--build-arg DOCKER_PREFIX=${DOCKER_PREFIX} \
      		--build-arg ROS_DISTRO=${ROS_DISTRO} \
      		--build-arg GZ_VERSION=${GZ_VERSION} \
      		--build-arg USERNAME=$(USER) \
      		--build-arg USER_UID=$(shell id -u) \
      		--build-arg USER_GID=$(shell id -g) \
      		--build-arg PROJECTS_DIR=$(PROJECTS_DIR)/.. \
      		--build-arg PROJECT_NAME=$(PROJECT_NAME) .

run:
	@if [ ! -f ${PROJECTS_DIR}/${PROJECT_NAME}/.devcontainer/bash_history ]; then touch ${PROJECTS_DIR}/${PROJECT_NAME}/.devcontainer/bash_history; fi
	@docker run -ti \
		--rm --privileged --network="host" \
		--env="TERM=xterm-256color" \
	    	--env="DISPLAY" --ipc=host \
		--hostname=${PROJECT_NAME} \
		--add-host=${PROJECT_NAME}:127.0.0.1 \
		--mount source=/tmp/.X11-unix,target=/tmp/.X11-unix,type=bind,consistency=cached \
		--mount source=/dev/dri,target=/dev/dri,type=bind,consistency=cached \
		--mount source=${PROJECTS_DIR}/${PROJECT_NAME}/.devcontainer/bash_history,target=${HOME}/.bash_history,type=bind \
		--mount source=${HOME}/.ssh,target=${HOME}/.ssh,type=bind \
    		--mount source=${PROJECTS_DIR}/${PROJECT_NAME},target=$(PROJECTS_DIR)/${PROJECT_NAME},type=bind \
		--workdir ${PROJECTS_DIR}/${PROJECT_NAME} \
		--name ${PROJECT_NAME} ${PROJECT_NAME}

