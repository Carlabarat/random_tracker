import json
import os
from google.cloud import pubsub_v1
from random_movement import PersonMovementGenerator


class PubSubMovementGenerator(PersonMovementGenerator):

    def __init__(self, project_id, topic_id, also_write_csv=False, **kwargs):
        super().__init__(**kwargs)
        self.also_write_csv = also_write_csv
        self.topic_path = f"projects/{project_id}/topics/{topic_id}"
        self.publisher = pubsub_v1.PublisherClient()
        print(f"[Pub/Sub] Conectado al topic: {self.topic_path}")

    def _publish(self, position):
        try:
            payload = json.dumps(position, default=str).encode("utf-8")
            future = self.publisher.publish(
                self.topic_path,
                data=payload,
                user_id=str(position.get("user_id", "unknown")),
            )
            future.add_done_callback(self._on_publish_done)
        except Exception as exc:
            print(f"[Pub/Sub] Error publicando para user {position.get('user_id')}: {exc}")

    @staticmethod
    def _on_publish_done(future):
        try:
            future.result()
        except Exception as exc:
            print(f"[Pub/Sub] Fallo en entrega: {exc}")

    def write_element(self, position, filename, mode="a"):
        self._publish(position)
        if self.also_write_csv:
            super().write_element(position, filename, mode)


def main():
    import sys, threading, time

    PROJECT_ID = os.environ.get("GCP_PROJECT_ID", "prueba-risk-dp")
    TOPIC_ID   = os.environ.get("PUBSUB_TOPIC_ID", "tracker-positions")
    ALSO_CSV   = os.environ.get("ALSO_WRITE_CSV", "false").lower() == "true"

    num_users = 1
    interval_seconds = 2
    speed_mps = 1.4

    i = 1
    while i < len(sys.argv):
        if sys.argv[i] in ("--users", "-u"):
            num_users = int(sys.argv[i + 1]); i += 2
        elif sys.argv[i] in ("--time", "-t"):
            interval_seconds = float(sys.argv[i + 1]); i += 2
        elif sys.argv[i] in ("--speed", "-s"):
            speed_mps = float(sys.argv[i + 1]); i += 2
        else:
            i += 1

    generator = PubSubMovementGenerator(
        project_id=PROJECT_ID,
        topic_id=TOPIC_ID,
        also_write_csv=ALSO_CSV,
        place_name="Valencia, Spain",
    )

    output_file = "live_tracking.csv"

    if num_users == 1:
        generator.generate_continuous_movement(
            output_file=output_file,
            interval_seconds=interval_seconds,
            speed_mps=speed_mps,
        )
    else:
        with open(output_file, "w") as f:
            f.write("user_id,timestamp,latitude,longitude,node_id,street_name,road_type,poi_name,poi_type\n")

        lock = threading.Lock()
        for user_id in range(1, num_users + 1):
            t = threading.Thread(
                target=generator.generate_user_movement_thread,
                args=(user_id, output_file, interval_seconds, speed_mps, lock),
                daemon=True,
            )
            t.start()
            print(f"Tracking iniciado para User {user_id}")

        try:
            while True:
                time.sleep(1)
        except KeyboardInterrupt:
            print("\nParado.")


if __name__ == "__main__":
    main()