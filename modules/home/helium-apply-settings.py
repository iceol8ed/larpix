import json
import os
import sys

import plyvel


def merge(dst, src):
    for key, value in src.items():
        if isinstance(value, dict) and isinstance(dst.get(key), dict):
            merge(dst[key], value)
        else:
            dst[key] = value


def update_json(path, data):
    try:
        with open(path) as f:
            current = json.load(f)
    except (FileNotFoundError, json.JSONDecodeError):
        current = {}

    merge(current, data)
    os.makedirs(os.path.dirname(path), exist_ok=True)

    tmp = f"{path}.tmp"
    with open(tmp, "w") as f:
        json.dump(current, f, separators=(",", ":"))
    os.chmod(tmp, 0o600)
    os.replace(tmp, path)


settings_path, config_dir = sys.argv[1], sys.argv[2]
with open(settings_path) as f:
    managed = json.load(f)

profile_dir = os.path.join(config_dir, "Default")
os.makedirs(profile_dir, exist_ok=True)

update_json(os.path.join(profile_dir, "Preferences"), managed["preferences"])
update_json(os.path.join(config_dir, "Local State"), managed["localState"])

for extension_id, values in managed["extensionSettings"].items():
    db_path = os.path.join(profile_dir, "Sync Extension Settings", extension_id)
    os.makedirs(db_path, exist_ok=True)
    db = plyvel.DB(db_path, create_if_missing=True)
    for key, value in values.items():
        encoded_value = json.dumps(value, separators=(",", ":")).encode()
        db.put(key.encode(), encoded_value)
    db.close()
