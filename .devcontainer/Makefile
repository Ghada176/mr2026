# Check if the environment variables are set
$(if $(PROJECT_NAME),,$(error The environment variable PROJECT_NAME is not set!))
$(if $(CONTAINER_PREFIX),,$(error The environment variable CONTAINER_PREFIX is not set!))
$(if $(CONTAINER_REGISTRY),,$(error The environment variable CONTAINER_REGISTRY is not set!))
$(if $(ROS_DISTRO),,$(error The environment variable ROS_DISTRO is not set!))
$(if $(GZ_VERSION),,$(error The environment variable GZ_VERSION is not set!))


PROJECT_ROOT = $(shell pwd)
SHELL = /usr/bin/env bash
DOCKER_IMAGE_BASE=$(CONTAINER_PREFIX)-$(ROS_DISTRO)
CONTAINER_ENGINE ?= docker

all: help

help:
	@echo ""
	@echo "   Help Menu - using \"$(CONTAINER_ENGINE)\""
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
	@echo "   $(CONTAINER_ENGINE) login -u ${CONTAINER_REGISTRY}   - login to registry"
	@echo "   $(CONTAINER_ENGINE) login registry.it.tuwien.ac.at -u USERNAME"
	@echo "   $(CONTAINER_ENGINE) image prune      - deletes all unlinked images"
	@echo "   $(CONTAINER_ENGINE) system prune -a  - removes unused containers, networks, images, and cache"
	@echo "   $(CONTAINER_ENGINE) system df        - docker disk usage"
	@echo ""

engine_info:
	@echo "Using \"$(CONTAINER_ENGINE)\""

fix-permissions:
	@sudo chown -R $(USER):$(USER) user

attach:
	@$(CONTAINER_ENGINE) exec -it -e TERM=xterm-256color -w $(PROJECT_ROOT) $(PROJECT_NAME) bash

base: engine_info
	@echo "${CONTAINER_REGISTRY}/${DOCKER_IMAGE_BASE}"
	@$(CONTAINER_ENGINE) build --rm -t ${CONTAINER_REGISTRY}/${DOCKER_IMAGE_BASE}  -f Dockerfile-base  --build-arg GZ_VERSION=${GZ_VERSION} --build-arg ROS_DISTRO=${ROS_DISTRO} .

base-no-cache: engine_info
	@$(CONTAINER_ENGINE) build --no-cache --rm -t ${CONTAINER_REGISTRY}/${DOCKER_IMAGE_BASE}  -f Dockerfile-base  --build-arg GZ_VERSION=${GZ_VERSION} --build-arg ROS_DISTRO=${ROS_DISTRO} .

push: engine_info
	@$(CONTAINER_ENGINE) push $(CONTAINER_REGISTRY)/$(DOCKER_IMAGE_BASE)

pull: engine_info
	@$(CONTAINER_ENGINE) pull $(CONTAINER_REGISTRY)/$(DOCKER_IMAGE_BASE)

containers: engine_info
	@$(CONTAINER_ENGINE) ps -a  --format "table {{.Names}}\t{{.ID}}\t{{.Status}}"

remove: engine_info
	@$(CONTAINER_ENGINE) stop $(PROJECT_NAME); $(CONTAINER_ENGINE) rm $(PROJECT_NAME)

rmi: engine_info
	@$(CONTAINER_ENGINE) image rm -f $$($(CONTAINER_ENGINE) images -a -q --filter "reference=*$(PROJECT_NAME)*")

prune: engine_info
	$(CONTAINER_ENGINE) image prune

build-run: engine_info
	@$(CONTAINER_ENGINE) build -f Dockerfile -t ${PROJECT_NAME} \
      		--build-arg USERNAME=$(USER) \
      		--build-arg USER_UID=$(shell id -u) \
      		--build-arg USER_GID=$(shell id -g) \
      		--build-arg PROJECTS_DIR=$(PROJECTS_DIR)/.. \
      		--build-arg PROJECT_NAME=$(PROJECT_NAME) \
      		--build-arg CONTAINER_REGISTRY=${CONTAINER_REGISTRY} \
      		--build-arg CONTAINER_PREFIX=${CONTAINER_PREFIX} \
      		--build-arg ROS_DISTRO=${ROS_DISTRO} \
      		--build-arg GZ_VERSION=${GZ_VERSION}  .

run: engine_info
	@if [ ! -d ${PROJECTS_DIR}/${PROJECT_NAME}/.devcontainer/user ]; then tar -xzf ${PROJECTS_DIR}/${PROJECT_NAME}/.devcontainer/user.tar.gz -C ${PROJECTS_DIR}/${PROJECT_NAME}/.devcontainer/; fi
	@$(CONTAINER_ENGINE) run -ti \
		--rm --privileged --network="host" \
		--env="TERM=xterm-256color" \
	    --env="DISPLAY" --ipc=host \
		--hostname=${PROJECT_NAME} \
		--add-host=${PROJECT_NAME}:127.0.0.1 \
        --userns=keep-id  \
		--mount source=/tmp/.X11-unix,target=/tmp/.X11-unix,type=bind,consistency=cached \
		--mount source=/dev/dri,target=/dev/dri,type=bind,consistency=cached \
		--mount source=${HOME}/.ssh,target=${HOME}/.ssh,type=bind \
    	--mount source=${PROJECTS_DIR}/${PROJECT_NAME},target=$(PROJECTS_DIR)/${PROJECT_NAME},type=bind \
		--workdir ${PROJECTS_DIR}/${PROJECT_NAME} \
		--name ${PROJECT_NAME} ${PROJECT_NAME}

