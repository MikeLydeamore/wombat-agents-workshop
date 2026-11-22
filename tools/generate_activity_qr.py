#!/usr/bin/env python3
"""Generate local QR artwork; normal Quarto renders need no Python packages."""

import argparse
import json
from pathlib import Path
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parent.parent


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--notes-url", help="Published notes root, including any path prefix")
    args = parser.parse_args()
    manifest_path = ROOT / "activities.json"
    manifest = json.loads(manifest_path.read_text())
    if args.notes_url:
        manifest["notes_base_url"] = args.notes_url.rstrip("/") + "/"
        manifest["delivery_url_configured"] = True
    parsed = urlsplit(manifest["notes_base_url"])
    if parsed.scheme not in {"http", "https"} or not parsed.netloc or parsed.query or parsed.fragment:
        parser.error("Use an absolute HTTP(S) notes root without a query or fragment.")
    try:
        import segno
    except ImportError:
        parser.error("Install tools/requirements-handoffs.txt in a virtual environment first.")
    destination = ROOT / "slides/assets/activities"
    destination.mkdir(parents=True, exist_ok=True)
    for activity in manifest["activities"]:
        url = manifest["notes_base_url"] + activity["path"] + "#" + activity["anchor"]
        qr = segno.make(url, error="m", micro=False, boost_error=False)
        qr.save(destination / f'{activity["id"]}.svg', scale=6, border=4,
                xmldecl=False, svgns=True, desc=url)
        print(f'{activity["label"]}: {url}')
    if args.notes_url:
        manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")
    print("QR artwork updated. Publish matching notes before using phone links in a session.")


if __name__ == "__main__":
    main()
