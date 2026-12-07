"""Promote a Google Play release from one track to another (by default alpha -> production).

Used by .github/workflows/play-promote.yml. Copies the version codes, name and release notes of
a release in the source track into a new release in the target track, in one Play edit.

Environment:
  PLAY_SERVICE_ACCOUNT_JSON  service account key (needs "Release to production" in Play Console)
  PLAY_PACKAGE               e.g. dev.guillermofranco.instantreplay
  FROM_TRACK, TO_TRACK       track ids, e.g. alpha, production
  VERSION_CODE               optional: which release of FROM_TRACK; default its highest code
  STATUS                     draft | completed | inProgress
  USER_FRACTION              for inProgress: share of users, e.g. 0.2
  DRY_RUN                    "true" to print the release without committing the edit
"""

import json
import os
import sys

from google.oauth2 import service_account
from googleapiclient.discovery import build


def fail(message):
    print(f"::error::{message}")
    sys.exit(1)


def main():
    package = os.environ["PLAY_PACKAGE"]
    from_track = os.environ.get("FROM_TRACK", "alpha")
    to_track = os.environ.get("TO_TRACK", "production")
    wanted = os.environ.get("VERSION_CODE", "").strip()
    status = os.environ.get("STATUS", "draft")
    fraction = os.environ.get("USER_FRACTION", "").strip()
    dry_run = os.environ.get("DRY_RUN") == "true"

    if status not in ("draft", "completed", "inProgress"):
        fail(f"Unknown status {status!r}")
    if status == "inProgress" and not fraction:
        fail("A staged rollout (inProgress) needs USER_FRACTION, e.g. 0.2")

    credentials = service_account.Credentials.from_service_account_info(
        json.loads(os.environ["PLAY_SERVICE_ACCOUNT_JSON"]),
        scopes=["https://www.googleapis.com/auth/androidpublisher"],
    )
    edits = build("androidpublisher", "v3", credentials=credentials, cache_discovery=False).edits()
    edit_id = edits.insert(packageName=package, body={}).execute()["id"]

    source = edits.tracks().get(packageName=package, editId=edit_id, track=from_track).execute()
    releases = [r for r in source.get("releases", []) if r.get("versionCodes")]
    for r in releases:
        print(f"{from_track}: {r.get('name')} {r['versionCodes']} ({r.get('status')})")
    if wanted:
        releases = [r for r in releases if wanted in r["versionCodes"]]
        if not releases:
            fail(f"Track {from_track} has no release with version code {wanted}")
    if not releases:
        fail(f"Track {from_track} has no release to promote")
    release = max(releases, key=lambda r: max(int(c) for c in r["versionCodes"]))

    promoted = {
        "name": release.get("name"),
        "versionCodes": release["versionCodes"],
        "status": status,
    }
    if release.get("releaseNotes"):
        promoted["releaseNotes"] = release["releaseNotes"]
    if status == "inProgress":
        promoted["userFraction"] = float(fraction)
    print(f"-> {to_track}: {json.dumps(promoted, ensure_ascii=False)}")

    if dry_run:
        edits.delete(packageName=package, editId=edit_id).execute()
        print("Dry run: nothing changed in Play Console.")
        return

    edits.tracks().update(
        packageName=package,
        editId=edit_id,
        track=to_track,
        body={"track": to_track, "releases": [promoted]},
    ).execute()
    edits.commit(packageName=package, editId=edit_id).execute()
    if status == "draft":
        print(f"Draft saved in {to_track}: send it for review in Play Console.")
    else:
        print(f"Committed to {to_track}: Google reviews it, then it goes live (managed publishing is off).")


if __name__ == "__main__":
    main()
