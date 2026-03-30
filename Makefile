# Check if the environment variables are set
$(if $(PROJECT_NAME),,$(error The environment variable PROJECT_NAME is not set!))


PROJECT_ROOT = $(shell pwd)
SHELL = /usr/bin/env bash
BUILD_TYPE = Debug
RED = \033[0;31m
GREEN = \033[0;32m
ORANGE = \033[0;33m
NC = \033[0m # No Color
include *.mk

all: help


help:
	@echo ""
	@echo "   Help Menu"
	@echo ""
	@echo "   make build             - builds workspace"
	@echo "   make clean             - removes install, build, log"
	@echo "   make clone             - clones the subrepostories needed"
	@echo "   make base              - builds the base image used by the devcontainer"
	@echo "   make attach            - attaches the bash to the running project container"
	@echo ""

check_in_container:
	@if [ ! -f /.dockerenv ] && [ ! -f /run/.containerenv ]; then \
		printf "$(ORANGE)WARNING: This target must be run inside a container!\n"; \
		printf " --> excute:$(NC) make attach"; \
		kill -INT $$PPID; \
	fi

attach:
	@make -f .devcontainer/Makefile attach
	
base:
	cd ./.devcontainer; make base
	
pull:
	cd ./.devcontainer; make pull

clean-ws00:
	rm -rf ./ws00/install ./ws00/build  ./ws00/log

clean-ws01:
	rm -rf ./ws01/install ./ws01/build  ./ws01/log

clean-ws02:
	rm -rf ./ws02/install ./ws02/build  ./ws02/log

clean-all: clean-ws00 clean-ws01 clean-ws02
	rm -rf ./install ./build  ./log

delete-packages: clean-all
	rm -rf ./ws00/src/*
	rm -rf ./ws01/src/*
	rm -rf ./ws02/src/*

build:  check_in_container \
	build-ws00 \
	build-ws01 \
	build-ws02 \
	merge-compile-commands

build-ws00: check_in_container
	cd ${PROJECT_ROOT}/ws00; \
	source /opt/ros/${ROS_DISTRO}/setup.bash; \
	colcon build --symlink-install --cmake-args -DCMAKE_BUILD_TYPE=${BUILD_TYPE} -DCMAKE_EXPORT_COMPILE_COMMANDS=ON

build-ws01: check_in_container
	cd ${PROJECT_ROOT}/ws01; \
	source /opt/ros/${ROS_DISTRO}/setup.bash; \
	source ${PROJECT_ROOT}/ws00/install/setup.bash; \
	colcon build --symlink-install --cmake-args -DCMAKE_BUILD_TYPE=${BUILD_TYPE} -DCMAKE_EXPORT_COMPILE_COMMANDS=ON

build-ws02: check_in_container
	source /opt/ros/${ROS_DISTRO}/setup.bash; \
	source ${PROJECT_ROOT}/ws00/install/setup.bash; \
	source ${PROJECT_ROOT}/ws01/install/setup.bash; \
	cd ${PROJECT_ROOT}/ws02; \
	colcon build --symlink-install --cmake-args -DCMAKE_BUILD_TYPE=${BUILD_TYPE} -DCMAKE_EXPORT_COMPILE_COMMANDS=ON

rosdep: check_in_container
	rosdep update; \
	rosdep install --from-paths ./ws00/src --ignore-src -r -y; \
	rosdep install --from-paths ./ws01/src --ignore-src -r -y; \
	rosdep install --from-paths ./ws02/src --ignore-src -r -y

merge-compile-commands:
	python3 $(PROJECT_ROOT)/merge_compile_commands.py