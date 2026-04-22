# Syncing a Palm Vx on Ubuntu Linux (via USB‑Serial) using J‑Pilot in Docker

This guide explains how to connect and synchronize a **Palm Vx PDA**
with a modern **Ubuntu Linux** system using a **USB‑to‑Serial adapter**
and **J‑Pilot running inside Docker**.

Even though Palm devices are over two decades old, they can still be
synchronized successfully on modern systems with a small compatibility
setup.

------------------------------------------------------------------------

## Hardware Required

You will need:

-   Palm Vx PDA
-   Palm serial cradle or cable
-   USB → Serial adapter (RS‑232)
-   Ubuntu Linux system
-   Docker installed

### Connection Flow

    Palm Vx
       │
    Palm serial cradle
       │
    USB‑to‑Serial adapter
       │
    Ubuntu PC
       │
    Docker container running J‑Pilot

------------------------------------------------------------------------

# Step 1 --- Connect the Hardware

1.  Connect the **Palm cradle** to the **USB‑to‑Serial adapter**
2.  Plug the adapter into your Linux computer
3.  Verify the device appears in Linux

Run:

``` bash
dmesg | grep tty
```

Typical output:

    usb 3-2: FTDI USB Serial Device converter now attached to ttyUSB0

Your Palm device will normally appear as:

    /dev/ttyUSB0

------------------------------------------------------------------------

# Step 2 --- Build or Obtain the J‑Pilot Docker Image

If you already have the image:

    jpilot-snapshot:latest

you can skip this step.

Otherwise build it:

``` bash
docker build -t jpilot-snapshot .
```

------------------------------------------------------------------------

# Step 3 --- Create the Run Script

Create a file named:

    runme.sh

Script contents:

``` bash
#!/bin/bash

CONTAINER_NAME="jpilot"
IMAGE_NAME="jpilot-snapshot:latest"

mkdir -p jpilot_home

xhost +local:docker >/dev/null

# Create container if it does not exist
if [ "$(docker ps -a -q -f name=^/${CONTAINER_NAME}$)" == "" ]; then
    echo "Creating container..."

    docker create -it         --name $CONTAINER_NAME         -e DISPLAY=$DISPLAY         --device=/dev/ttyUSB0         -v /tmp/.X11-unix:/tmp/.X11-unix         -v $(pwd)/jpilot_home:/root         -v $(pwd):/data         $IMAGE_NAME         bash
fi

# Start container
docker start $CONTAINER_NAME >/dev/null

# Launch J-Pilot
docker exec -it $CONTAINER_NAME bash -c "jpilot"
```

Make it executable:

``` bash
chmod +x runme.sh
```

------------------------------------------------------------------------

# Step 4 --- Launch J‑Pilot

Run:

``` bash
./runme.sh
```

The J‑Pilot graphical interface should open.

------------------------------------------------------------------------

# Step 5 --- Configure Serial Port

Inside J‑Pilot:

    File → Preferences → Port

Set:

    Port: /dev/ttyUSB0
    Speed: 57600

------------------------------------------------------------------------

# Step 6 --- Perform a HotSync

1.  Place the Palm Vx in the cradle
2.  Press the **HotSync button**
3.  Immediately click **Sync** in J‑Pilot

You should see synchronization messages for:

-   Contacts
-   Calendar
-   Tasks
-   Notes

------------------------------------------------------------------------

# Step 7 --- Verify Data

After synchronization, your data will appear inside J‑Pilot.

All persistent data is stored locally in:

    ./jpilot_home

This directory is mounted into the Docker container so your Palm data
remains available between runs.

------------------------------------------------------------------------

# Troubleshooting

## Check the serial device

    ls /dev/ttyUSB*

If needed modify the script:

    --device=/dev/ttyUSB1

------------------------------------------------------------------------

## Permission errors

Add your user to the dialout group:

``` bash
sudo usermod -aG dialout $USER
```

Then log out and log back in.

------------------------------------------------------------------------

## Test connection with pilot-link

    pilot-xfer -p /dev/ttyUSB0 -l

If databases are listed, communication with the Palm device works.

------------------------------------------------------------------------

# Why Use Docker?

Running J‑Pilot inside Docker helps because:

-   Many Palm tools rely on old libraries
-   Modern Linux distributions removed some dependencies
-   Docker provides a stable and repeatable environment

------------------------------------------------------------------------

# Daily Workflow

    Connect Palm cradle
    ↓
    ./runme.sh
    ↓
    Press HotSync
    ↓
    Data synchronized

------------------------------------------------------------------------

# Result

You now have a fully working **Palm Vx synchronization setup on Ubuntu
Linux** using modern tooling while preserving compatibility with classic
Palm OS devices.
