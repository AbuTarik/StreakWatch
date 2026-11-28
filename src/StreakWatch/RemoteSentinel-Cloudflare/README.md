# StreakWatch Remote Sentinel

This component solves one specific problem: **LIVE detection and notifications while
your Windows PC is off, asleep, or away from the internet.**

It does **not** watch Twitch, play video, emulate viewers, claim Channel Points, or
attempt to preserve Watch Streaks. It only checks whether configured channels are
LIVE and sends a Discord notification.

## Why Discord webhook instead of a bot?

A webhook is the better default for StreakWatch:

- no Discord bot token
- no bot process to keep online
- no OAuth/bot invite flow
- one secret URL is enough to post to a channel
- works directly from Cloudflare Worker

You can optionally put your Discord numeric user ID in `DISCORD_USER_ID` and LIVE
alerts will mention you.

## Cloudflare setup

1. Create a free Cloudflare account.
2. Install Node.js on any PC you use for setup.
3. Open this folder in Terminal.
4. Run:
   `npm install`
5. Log in:
   `npx wrangler login`
6. Create the KV namespace:
   `npx wrangler kv namespace create STATE`
7. Copy the returned namespace id into `wrangler.toml`.
8. Create preview KV too if Wrangler asks for it, or reuse/create a second namespace.
9. Set your Discord webhook secret:
   `npx wrangler secret put DISCORD_WEBHOOK_URL`
   Paste the webhook URL only when prompted.
10. Optional manual-run protection:
   `npx wrangler secret put STATUS_TOKEN`
11. Edit `CHANNELS` in `wrangler.toml`.
12. Deploy:
   `npm run deploy`

The included cron runs once per minute.

## Create a Discord webhook

Discord server/channel:
Edit Channel -> Integrations -> Webhooks -> New Webhook -> Copy Webhook URL.

Treat the webhook URL like a password. Do not put it in GitHub, screenshots, logs,
or `wrangler.toml`. Store it only as a Cloudflare secret.

## PC behavior

- If your PC is ON: normal StreakWatch handles LIVE detection and auto-open locally.
- If your PC is OFF/asleep: Remote Sentinel can still notify Discord.
- When the PC later starts, V9.7.0 has "open already-live on startup" enabled by
  default, so a currently LIVE watched channel can be picked up by the local app.
- A powered-off PC cannot open Firefox until it powers on. Remote Sentinel does not
  attempt remote-control or fake browser viewing.

## Notes

The Twitch endpoint used here is the same unofficial public web GraphQL signal used
by the local fallback design. It can change at any time. If Twitch changes it,
Remote Sentinel may need an update.
