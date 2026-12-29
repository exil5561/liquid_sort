"""Update only the existing Liquid Sort Puzzle iOS 1.0 en-CA draft. No submissions."""
import hashlib
import os
from pathlib import Path
import struct
import time
from urllib.parse import urlparse

import requests

ROOT = Path(__file__).resolve().parent
APP = "6797199854"
BUNDLE = "com.taslaktech.games.liquidsort"
LOCALE = "en-CA"
SCREENS = {"APP_IPHONE_67": ("iPhone", 1320, 2868),
           "APP_IPAD_PRO_3GEN_129": ("iPad", 2064, 2752)}


def request(path, method="GET", payload=None, **filters):
    import jwt
    now = int(time.time())
    token = jwt.encode(
        {"iss": os.environ["APP_STORE_CONNECT_ISSUER_ID"], "iat": now,
         "exp": now + 600, "aud": "appstoreconnect-v1"},
        os.environ["APP_STORE_CONNECT_PRIVATE_KEY"], algorithm="ES256",
        headers={"kid": os.environ["APP_STORE_CONNECT_KEY_IDENTIFIER"]})
    response = requests.request(
        method, "https://api.appstoreconnect.apple.com/v1/" + path,
        params=filters, headers={"Authorization": "Bearer " + token},
        json={"data": payload} if payload else None, timeout=60, allow_redirects=False)
    if not 200 <= response.status_code < 300:
        raise RuntimeError(f"Apple returned {response.status_code} for {method} {path}")
    doc = response.json()
    if doc.get("links", {}).get("next"):
        raise RuntimeError(f"Ambiguous paginated result for {path}")
    return doc["data"]


def choose(rows, **expected):
    hits = [row for row in rows if all(row["attributes"].get(k) == v for k, v in expected.items())]
    if len(hits) != 1:
        raise RuntimeError(f"Expected exactly one record matching {expected}")
    return hits[0]


def update(row, **values):
    changed = {k: v for k, v in values.items() if v != row["attributes"].get(k)}
    if not changed:
        return
    path = row["type"] + "/" + row["id"]
    request(path, "PATCH", {"type": row["type"], "id": row["id"], "attributes": changed})
    choose([request(path)], **changed)
    print("Verified", row["type"], ", ".join(changed))


def create(kind, parent, relation, **attrs):
    return request(kind, "POST", {
        "type": kind, "attributes": attrs,
        "relationships": {relation: {"data": {"type": parent["type"], "id": parent["id"]}}}
    })


def screenshots(folder, w, h):
    files = sorted((ROOT / "store" / "Liquid-Sort-Puzzle-EN" / folder).glob("*.png"))
    if [f.name[:2] for f in files] != [f"{i:02d}" for i in range(1, 9)]:
        raise RuntimeError(f"Missing or unordered {folder} screenshots")
    for file in files:
        with file.open("rb") as stream:
            header = stream.read(26)
        if header[:8] != b"\x89PNG\r\n\x1a\n" or struct.unpack(">IIBB", header[16:]) != (w, h, 8, 2):
            raise RuntimeError(f"Invalid RGB screenshot {file.name}")
    return files


def upload(group, file):
    data = file.read_bytes()
    item = create("appScreenshots", group, "appScreenshotSet",
                  fileName=file.name, fileSize=len(data))
    path = "appScreenshots/" + item["id"]
    for op in item["attributes"]["uploadOperations"]:
        url = urlparse(op["url"])
        if url.scheme != "https" or not (url.hostname or "").endswith(".apple.com") or op["method"] != "PUT":
            raise RuntimeError("Unexpected asset destination")
        start = op["offset"]
        headers = {h["name"]: h["value"] for h in op["requestHeaders"]}
        try:
            response = requests.put(op["url"], data=data[start:start + op["length"]],
                                    headers=headers, timeout=120, allow_redirects=False)
            if not 200 <= response.status_code < 300:
                raise RuntimeError(f"Upload failed for {file.name}")
        except requests.RequestException:
            raise RuntimeError(f"Network error uploading {file.name}") from None
    # Apple requires the source file checksum for the v1 appScreenshots endpoint.
    request(path, "PATCH", {"type": item["type"], "id": item["id"], "attributes": {
        "uploaded": True, "sourceFileChecksum": hashlib.md5(data, usedforsecurity=False).hexdigest()}})
    for _ in range(45):
        state = request(path)["attributes"]["assetDeliveryState"]["state"]
        if state == "COMPLETE":
            print("Verified", file.parent.name, file.name)
            return
        if state == "FAILED":
            break
        time.sleep(2)
    raise RuntimeError(f"Check delivery of {file.name} in App Store Connect")


def sync_screens(localization, files):
    sets = request(f"appStoreVersionLocalizations/{localization['id']}/appScreenshotSets")
    for display, images in files.items():
        group = next((x for x in sets if x["attributes"]["screenshotDisplayType"] == display), None)
        if not group:
            group = create("appScreenshotSets", localization, "appStoreVersionLocalization",
                           screenshotDisplayType=display)
        path = f"appScreenshotSets/{group['id']}/appScreenshots"
        existing = request(path)
        # Only resume a matching prefix. Never delete, reorder or replace existing artwork.
        if len(existing) > len(images):
            raise RuntimeError(f"Existing artwork in {display}")
        for row, image in zip(existing, images):
            attrs = row["attributes"]
            digest = hashlib.md5(image.read_bytes(), usedforsecurity=False).hexdigest()
            if (attrs["fileName"] != image.name or attrs["sourceFileChecksum"] != digest
                    or attrs["assetDeliveryState"]["state"] != "COMPLETE"):
                raise RuntimeError(f"Unrecognized or incomplete artwork in {display}")
        for image in images[len(existing):]:
            upload(group, image)
        if [x["attributes"]["fileName"] for x in request(path)] != [x.name for x in images]:
            raise RuntimeError(f"Verify order in {display}")


def main():
    def read(name):
        return (ROOT / "metadata" / (name + ".txt")).read_text(encoding="utf-8").strip()

    def localized(name):
        return read(LOCALE + "/" + name)

    files = {key: screenshots(*spec) for key, spec in SCREENS.items()}
    choose([request(f"apps/{APP}")], bundleId=BUNDLE)
    version = choose(request(f"apps/{APP}/appStoreVersions", **{
        "filter[platform]": "IOS", "filter[versionString]": "1.0"}),
        platform="IOS", versionString="1.0", appVersionState="PREPARE_FOR_SUBMISSION")
    path = "appStoreVersions/" + version["id"]
    loc = choose(request(path + "/appStoreVersionLocalizations"), locale=LOCALE)
    review = request(path + "/appStoreReviewDetail")
    if not review:
        raise RuntimeError("Missing review contact. Preserve existing contact details.")
    info = choose(request(f"apps/{APP}/appInfos"), state="PREPARE_FOR_SUBMISSION")
    app_loc = choose(request(f"appInfos/{info['id']}/appInfoLocalizations"), locale=LOCALE)
    if app_loc["attributes"]["name"] != localized("name"):
        raise RuntimeError("Unexpected product name")
    update(loc, description=localized("description"), keywords=localized("keywords"),
           marketingUrl=localized("marketing_url"), supportUrl=localized("support_url"),
           promotionalText=localized("promotional_text"))
    if not version["attributes"].get("copyright"):
        update(version, copyright=read("copyright"))
    update(review, notes=read("review_information/notes"))
    update(app_loc, subtitle=localized("subtitle"), privacyPolicyUrl=localized("privacy_url"))
    sync_screens(loc, files)


if __name__ == "__main__":
    main()
