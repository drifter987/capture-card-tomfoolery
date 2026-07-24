#!/usr/bin/env bash

read -rp "Enter capture card number (e.g. 0 for default): " CAPTURE_CARD_DEVICE

if [[ -z "$CAPTURE_CARD_DEVICE" ]]; then
    echo "No device number provided. continuing with default (0)"
    CAPTURE_CARD_DEVICE=0
fi

echo
echo "Available audio inputs:"

mapfile -t SOURCES < <(pactl list short sources | awk '{print $2}' | grep "alsa_input")

select AUDIO_SOURCE in "${SOURCES[@]}"; do
    if [[ -n "$AUDIO_SOURCE" ]]; then
        break
    fi
    echo "Invalid selection."
done

echo "Selected audio source: $AUDIO_SOURCE"

LOOPBACK_ID=$(pactl load-module module-loopback \
    source="$AUDIO_SOURCE" \
    latency_msec=10)

cleanup() {
    pactl unload-module "$LOOPBACK_ID" >/dev/null
}

trap cleanup EXIT

mpv "av://v4l2:/dev/video$CAPTURE_CARD_DEVICE" \
    --profile=low-latency \
    --untimed \
    --demuxer-lavf-o=input_format=mjpeg,video_size=1920x1080,framerate=180