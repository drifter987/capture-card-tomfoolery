#!/usr/bin/env bash

read -rp "Enter capture card number (e.g. 0 for default): " CAPTURE_CARD_DEVICE

if [[ -z "$CAPTURE_CARD_DEVICE" ]]; then
    echo "No device number provided. continuing with default (0)"
    CAPTURE_CARD_DEVICE=0
fi

mpv "av://v4l2:/dev/video$CAPTURE_CARD_DEVICE" \
    --profile=low-latency \
    --untimed \
    --demuxer-lavf-o=input_format=mjpeg,video_size=1920x1080,framerate=180