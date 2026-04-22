#!/bin/bash

CONTAINER_NAME="jpilot"
IMAGE_NAME="jpilot-snapshot:latest"

xhost +local:docker >/dev/null

# Check if container exists
if [ "$(docker ps -a -q -f name=^/${CONTAINER_NAME}$)" == "" ]; then
    echo "Creating container $CONTAINER_NAME..."

    docker create -it \
        --name $CONTAINER_NAME \
        -e DISPLAY=$DISPLAY \
        --device=/dev/ttyUSB0 \
        -v /tmp/.X11-unix:/tmp/.X11-unix \
        -v $(pwd)/jpilot_home:/root \
        -v $(pwd):/data \
        $IMAGE_NAME \
        bash
fi

# Start container if not running
if [ "$(docker ps -q -f name=^/${CONTAINER_NAME}$)" == "" ]; then
    docker start $CONTAINER_NAME
fi

# Run jpilot
docker exec -it $CONTAINER_NAME bash -c "jpilot"
