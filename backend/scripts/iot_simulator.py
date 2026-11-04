"""Publish deliberate test readings through the same MQTT path as ESP32 hardware."""

import argparse
import json
import random
import time

import paho.mqtt.client as mqtt


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--host", default="mqtt")
    parser.add_argument("--port", type=int, default=1883)
    parser.add_argument("--username", default="")
    parser.add_argument("--password", default="")
    parser.add_argument("--device", required=True)
    parser.add_argument("--sensor")
    parser.add_argument("--value", type=float)
    parser.add_argument("--minimum", type=float)
    parser.add_argument("--maximum", type=float)
    parser.add_argument("--cycles", type=int, default=1)
    parser.add_argument("--interval", type=float, default=2)
    parser.add_argument("--heartbeat", action="store_true")
    parser.add_argument("--source", choices=("IOT", "SIMULASI"), default="SIMULASI")
    args = parser.parse_args()

    if not args.heartbeat and not args.sensor:
        parser.error("--sensor wajib diisi kecuali saat memakai --heartbeat")
    if not args.heartbeat and args.value is None and (
        args.minimum is None or args.maximum is None
    ):
        parser.error("isi --value atau pasangan --minimum dan --maximum")
    if (
        not args.heartbeat
        and args.value is None
        and args.minimum is not None
        and args.maximum is not None
        and args.minimum > args.maximum
    ):
        parser.error("--minimum tidak boleh melebihi --maximum")

    client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2)
    if args.username:
        client.username_pw_set(args.username, args.password)
    client.connect(args.host, args.port, 60)
    client.loop_start()
    topic = (
        f"iotumkm/{args.device.upper()}/heartbeat"
        if args.heartbeat
        else f"iotumkm/{args.device.upper()}/{args.sensor.upper()}"
    )
    try:
        for _ in range(args.cycles):
            if args.heartbeat:
                payload = json.dumps({"status": "ONLINE", "source": args.source})
                label = "ONLINE"
            else:
                value = (
                    args.value
                    if args.value is not None
                    else round(random.uniform(args.minimum, args.maximum), 2)
                )
                payload = json.dumps({"value": value, "source": args.source})
                label = value
            result = client.publish(topic, payload, qos=1)
            result.wait_for_publish()
            print(f"{topic} -> {label}")
            time.sleep(args.interval)
    finally:
        client.loop_stop()
        client.disconnect()


if __name__ == "__main__":
    main()
