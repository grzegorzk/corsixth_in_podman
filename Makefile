#!/usr/bin/env make
SHELL=/bin/bash

DOCKER=podman

HOST_PATH_TO_THEME_HOSPITAL_ASSETS=$${HOST_PATH_TO_THEME_HOSPITAL_ASSETS?Please provide HOST_PATH_TO_THEME_HOSPITAL_ASSETS}
CONTAINER_PATH_TO_MOUNT_THEME_HOSPITAL_ASSETS=$${CONTAINER_PATH_TO_MOUNT_THEME_HOSPITAL_ASSETS?Please provide CONTAINER_PATH_TO_MOUNT_THEME_HOSPITAL_ASSETS}

NO_NETWORK=
NETWORK=$$([ -n "${NO_NETWORK}" ] && echo "none" || echo "host")

CORSIX_TH_IMAGE=corsix_th_arch
CORSIX_TH_CONTAINER=corsix_th_arch
UUID=$(shell id -u)
GUID=$(shell id -g)
UNAME=$(shell whoami)

ARCH_BASE_IMAGE=techgk/arch:latest

WITH_USERNS=$$(eval [ "podman" == "${DOCKER}" ] && echo "--userns=keep-id")

MAKERC=.makerc
include ${CURDIR}/${MAKERC}

list:
	@ $(MAKE) -pRrq -f Makefile : 2>/dev/null \
		| grep -e "^[^[:blank:]]*:$$\|#.*recipe to execute" \
		| grep -B 1 "recipe to execute" \
		| grep -e "^[^#]*:$$" \
		| sed -e "s/\(.*\):/\1/g" \
		| sort

build:
	@ ${DOCKER} build \
		--net=pasta:-4 \
		--build-arg USER_ID=${UUID} \
		--build-arg GROUP_ID=${GUID} \
		--build-arg USER_NAME=${UNAME} \
		--build-arg ARCH_BASE_IMAGE=${ARCH_BASE_IMAGE} \
		-t ${CORSIX_TH_IMAGE} .;

run:
	@ ${DOCKER} run -d --rm \
		--shm-size 2g \
		--network ${NETWORK} \
		--name "${CORSIX_TH_CONTAINER}" \
		${WITH_USERNS} \
		--security-opt label=type:container_runtime_t \
		-v /tmp/.X11-unix:/tmp/.X11-unix \
		--device /dev/dri \
		-v "$(HOME)"/.Xauthority:"/home/${UNAME}/.Xauthority":Z \
		--device /dev/video0 \
		-e DISPLAY \
		-e XAUTHORITY \
		-v ${XAUTHORITY}:${XAUTHORITY} \
		-v /etc/machine-id:/etc/machine-id \
		-v "$(HOME)"/.config/pulse/cookie:/home/${UNAME}/.config/pulse/cookie \
		-v /run/user/${UUID}/pulse:/run/user/${UUID}/pulse \
		-v /var/lib/dbus:/var/lib/dbus \
		--device /dev/snd \
		-e PULSE_SERVER=unix:${XDG_RUNTIME_DIR}/pulse/native \
		-v ${XDG_RUNTIME_DIR}/pulse/native:${XDG_RUNTIME_DIR}/pulse/native \
		-v "$(HOME)"/.config/pulse/cookie:/home/${UNAME}/.config/pulse/cookie \
		-v "${HOST_PATH_TO_THEME_HOSPITAL_ASSETS}":"${CONTAINER_PATH_TO_MOUNT_THEME_HOSPITAL_ASSETS}" \
		-v "${CURDIR}/docker_files/home/.config/CorsixTH":/home/${UNAME}/.config/CorsixTH \
		${CORSIX_TH_IMAGE}

logs:
	@ ${DOCKER} logs -f "${CORSIX_TH_CONTAINER}"

bash:
	@ ${DOCKER} exec -it "${CORSIX_TH_CONTAINER}" /bin/bash
