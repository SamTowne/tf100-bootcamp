# Discord Provisioning

This local script creates the initial TF100 pilot Discord structure
idempotently. It does not store or print the bot token.

## One-time setup

Create the Discord app and bot, install it into the TF100 server, and grant it
the permissions described in the launch plan. Then set the credentials in the
same terminal used to run the script:

```sh
export DISCORD_BOT_TOKEN='your-bot-token'
export DISCORD_GUILD_ID='1577744326887477369'
export DISCORD_CLIENT_ID='1577748179468685342'
```

Do not commit these values or paste the token into chat.

## Run

From the workspace root:

```sh
python3 out/discord/provision.py
```

The script creates or verifies:

- `#start-here`
- `#announcements`
- `#getting-started`
- `#lab-help`
- `#share-your-work`
- `#events`
- a `Facilitator` role

It applies read-only permissions to the first two channels and pins their
initial onboarding messages. Running it again is safe; it reuses existing
channels and skips messages with the same setup marker. It also creates a
non-expiring, unlimited-use invite for `#start-here` and prints the server
invite URL. It creates the December 12, 2026 external scheduled event when the
bot has **Manage Events** permission. If either optional operation is denied,
the channel setup still completes and the script prints a manual fallback.
