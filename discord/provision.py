#!/usr/bin/env python3
"""Provision the TF100 pilot Discord server without storing credentials."""

from __future__ import annotations

import json
import os
import sys
import time
import urllib.error
import urllib.request


API = "https://discord.com/api/v10"
GUILD_ID = os.environ.get("DISCORD_GUILD_ID", "1577744326887477369")
CLIENT_ID = os.environ.get("DISCORD_CLIENT_ID", "1577748179468685342")
TOKEN = os.environ.get("DISCORD_BOT_TOKEN")
READ_ONLY_CHANNELS = {"start-here", "announcements"}
SEND_MESSAGES = 1 << 11
INSTALL_PERMISSIONS = (
    (1 << 0)  # Create Instant Invite
    | (1 << 4)  # Manage Channels
    | (1 << 10)  # View Channels
    | (1 << 11)  # Send Messages
    | (1 << 13)  # Manage Messages
    | (1 << 14)  # Embed Links
    | (1 << 16)  # Read Message History
    | (1 << 28)  # Manage Roles
    | (1 << 34)  # Manage Threads
    | (1 << 35)  # Create Public Threads
    | (1 << 33)  # Manage Events
)

CHANNELS = [
    (
        "start-here",
        "Begin here: pilot repository, readiness check, rules, and support expectations.",
    ),
    (
        "announcements",
        "Read-only pilot announcements, reminders, and session updates.",
    ),
    (
        "getting-started",
        "Introduce yourself and ask setup-readiness questions.",
    ),
    (
        "lab-help",
        "Ask technical questions; use threads when a question needs follow-up.",
    ),
    (
        "share-your-work",
        "Optional learner progress and results. Remove secrets before sharing.",
    ),
    (
        "events",
        "Live walkthrough details, reminders, and event questions.",
    ),
]

START_HERE = """Welcome to the TF100 pilot.

Start here:
1. Read the pilot guide: https://github.com/SamTowne/tf100-bootcamp/blob/main/courses/tf100-static-site/PILOT.md
2. Complete the baseline setup and readiness validation.
3. Join the live walkthrough on Saturday, December 12, 2026 at 9:00 AM MST.

This pilot uses Floci locally and does not require an AWS account or real AWS credentials. Your machine must be able to run the Docker daemon.

Never post credentials, .tfvars files, Terraform state, employer-confidential data, private repository links, or personal information. Ask a moderator privately about safety or moderation concerns.
"""

ANNOUNCEMENTS = """TF100 pilot announcements will be posted here. This channel is read-only for learners.

The facilitator will post setup reminders, live-session details, and important changes here.
"""
DISCORD_INVITE = "https://discord.gg/AQu2vZv9a"
EVENT_NAME = "TF100 Static Site Walkthrough"
EVENT_START = "2026-12-12T16:00:00+00:00"
EVENT_END = "2026-12-12T18:20:00+00:00"


def request(method: str, path: str, payload: dict | None = None) -> object:
    if not TOKEN:
        raise RuntimeError(
            "DISCORD_BOT_TOKEN is not set. Set it in this terminal; do not paste it into chat."
        )
    body = None if payload is None else json.dumps(payload).encode()
    request_obj = urllib.request.Request(
        f"{API}{path}",
        data=body,
        method=method,
        headers={
            "Authorization": f"Bot {TOKEN}",
            "Content-Type": "application/json",
            "User-Agent": "TF100-Bootcamp-Provisioner/1.0",
        },
    )
    for attempt in range(3):
        try:
            with urllib.request.urlopen(request_obj) as response:
                data = response.read()
                return json.loads(data) if data else None
        except urllib.error.HTTPError as error:
            detail = error.read().decode("utf-8", errors="replace")
            if error.code == 429 and attempt < 2:
                retry_after = float(json.loads(detail).get("retry_after", 1))
                time.sleep(retry_after)
                continue
            raise RuntimeError(f"Discord API {method} {path} failed ({error.code}): {detail}") from error


def find_by_name(items: list[dict], name: str) -> dict | None:
    return next((item for item in items if item.get("name") == name), None)


def ensure_role(roles: list[dict]) -> dict:
    existing = find_by_name(roles, "Facilitator")
    if existing:
        return existing
    return request(
        "POST",
        f"/guilds/{GUILD_ID}/roles",
        {
            "name": "Facilitator",
            "permissions": str(SEND_MESSAGES | (1 << 13)),
            "mentionable": False,
            "reason": "TF100 pilot facilitator role",
        },
    )


def ensure_channel(channels: list[dict], name: str, topic: str) -> dict:
    existing = find_by_name(channels, name)
    if existing:
        return existing
    return request(
        "POST",
        f"/guilds/{GUILD_ID}/channels",
        {
            "name": name,
            "type": 0,
            "topic": topic,
            "reason": "TF100 pilot channel setup",
        },
    )


def ensure_read_only(
    channel_id: str,
    facilitator_id: str,
    bot_user_id: str,
    bot_role_ids: list[str],
) -> None:
    request(
        "PUT",
        f"/channels/{channel_id}/permissions/{GUILD_ID}",
        {"type": 0, "allow": "0", "deny": str(SEND_MESSAGES)},
    )
    request(
        "PUT",
        f"/channels/{channel_id}/permissions/{facilitator_id}",
        {"type": 0, "allow": str(SEND_MESSAGES), "deny": "0"},
    )
    request(
        "PUT",
        f"/channels/{channel_id}/permissions/{bot_user_id}",
        {"type": 1, "allow": str(SEND_MESSAGES), "deny": "0"},
    )
    for role_id in bot_role_ids:
        request(
            "PUT",
            f"/channels/{channel_id}/permissions/{role_id}",
            {"type": 0, "allow": str(SEND_MESSAGES), "deny": "0"},
        )


def ensure_message(channel_id: str, content: str, marker: str) -> None:
    messages = request("GET", f"/channels/{channel_id}/messages?limit=50")
    if any(marker in message.get("content", "") for message in messages):
        return
    message = request(
        "POST",
        f"/channels/{channel_id}/messages",
        {"content": f"{content}\n\n<!-- {marker} -->"},
    )
    request("PUT", f"/channels/{channel_id}/pins/{message['id']}")


def create_invite(channel_id: str) -> str:
    invite = request(
        "POST",
        f"/channels/{channel_id}/invites",
        {
            "max_age": 0,
            "max_uses": 0,
            "unique": False,
            "reason": "TF100 pilot public server invite",
        },
    )
    return f"https://discord.gg/{invite['code']}"


def ensure_event() -> str:
    events = request(
        "GET", f"/guilds/{GUILD_ID}/scheduled-events?with_user_count=false"
    )
    existing = next(
        (
            event
            for event in events
            if event.get("name") == EVENT_NAME
            and event.get("scheduled_start_time") == EVENT_START
        ),
        None,
    )
    if existing:
        return existing["id"]
    event = request(
        "POST",
        f"/guilds/{GUILD_ID}/scheduled-events",
        {
            "name": EVENT_NAME,
            "description": (
                "Live TF100 walkthrough: local Floci setup, Terraform init, "
                "test, plan, apply, verification, state inspection, and cleanup."
            ),
            "scheduled_start_time": EVENT_START,
            "scheduled_end_time": EVENT_END,
            "privacy_level": 2,
            "entity_type": 3,
            "entity_metadata": {"location": DISCORD_INVITE},
            "reason": "TF100 pilot live walkthrough",
        },
    )
    return event["id"]


def main() -> int:
    if not TOKEN:
        print(
            "Set DISCORD_BOT_TOKEN in this terminal before running this script.",
            file=sys.stderr,
        )
        return 2

    try:
        guild = request("GET", f"/guilds/{GUILD_ID}")
        roles = request("GET", f"/guilds/{GUILD_ID}/roles")
        channels = request("GET", f"/guilds/{GUILD_ID}/channels")
        bot_user = request("GET", "/users/@me")
        bot_member = request(
            "GET", f"/guilds/{GUILD_ID}/members/{bot_user['id']}"
        )
        facilitator = ensure_role(roles)
        bot_role_ids = bot_member.get("roles", [])
        channel_map = {}
        for name, topic in CHANNELS:
            channel = ensure_channel(channels, name, topic)
            channel_map[name] = channel
            if name in READ_ONLY_CHANNELS:
                ensure_read_only(
                    channel["id"],
                    facilitator["id"],
                    bot_user["id"],
                    bot_role_ids,
                )
        ensure_message(channel_map["start-here"]["id"], START_HERE, "tf100-start-here-v1")
        ensure_message(
            channel_map["announcements"]["id"],
            ANNOUNCEMENTS,
            "tf100-announcements-v1",
        )
        try:
            invite_url = create_invite(channel_map["start-here"]["id"])
        except RuntimeError as error:
            invite_url = None
            print(
                f"Could not create a server invite automatically: {error}",
                file=sys.stderr,
            )
        try:
            event_id = ensure_event()
        except RuntimeError as error:
            event_id = None
            print(
                f"Could not create the scheduled event automatically: {error}",
                file=sys.stderr,
            )
    except (RuntimeError, urllib.error.URLError) as error:
        print(error, file=sys.stderr)
        print(
            f"Confirm the bot is installed in guild {GUILD_ID} and has permission to manage channels and roles.",
            file=sys.stderr,
        )
        print(
            "Install link: "
            f"https://discord.com/oauth2/authorize?client_id={CLIENT_ID}"
            f"&scope=bot%20applications.commands&permissions={INSTALL_PERMISSIONS}",
            file=sys.stderr,
        )
        return 1

    print("TF100 Discord setup complete.")
    print("Created or verified the Facilitator role and six pilot channels.")
    print("Pinned onboarding messages in #start-here and #announcements.")
    if invite_url:
        print(f"Server invite URL: {invite_url}")
    else:
        print(
            "Create a server invite manually from #start-here; the bot needs "
            "Create Instant Invite to generate one automatically."
        )
    if event_id:
        print(f"Scheduled event ready: {EVENT_NAME} ({event_id})")
    else:
        print(
            "Create the scheduled event manually; the bot needs Manage Events "
            "permission for this step."
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
