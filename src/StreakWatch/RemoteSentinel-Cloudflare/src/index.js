/**
 * StreakWatch Remote Sentinel
 * Detection/notification only. It never opens Twitch or plays video.
 *
 * Secrets:
 *   DISCORD_WEBHOOK_URL
 * Optional vars:
 *   DISCORD_USER_ID  (mention this user on LIVE alerts)
 *
 * KV binding:
 *   STATE
 */
const TWITCH_GQL = "https://gql.twitch.tv/gql";
const TWITCH_WEB_CLIENT_ID = "kimne78kx3ncx6brgo4mv6wki5h1ko";

function configuredChannels(env) {
  const raw = String(env.CHANNELS || "");
  return [...new Set(
    raw.split(",")
       .map(x => x.trim().toLowerCase())
       .filter(x => /^[a-z0-9_]{1,25}$/.test(x))
  )].slice(0, 40);
}

function liveQuery(channel) {
  return {
    operationName: "StreakWatchLiveStatus",
    variables: { login: channel },
    query: `query StreakWatchLiveStatus($login:String!){
      user(login:$login){login stream{id createdAt}}
    }`
  };
}

async function checkOne(channel) {
  const r = await fetch(TWITCH_GQL, {
    method: "POST",
    signal: AbortSignal.timeout(12000),
    redirect: "error",
    headers: {
      "Client-ID": TWITCH_WEB_CLIENT_ID,
      "Content-Type": "application/json",
      "User-Agent": "Mozilla/5.0 StreakWatch-Remote-Sentinel/1.0",
      "Referer": `https://www.twitch.tv/${encodeURIComponent(channel)}`
    },
    body: JSON.stringify(liveQuery(channel))
  });

  if (!r.ok)
    throw new Error(`Twitch GQL HTTP ${r.status}`);

  const j = await r.json();
  if (j?.errors?.length || !j?.data || !("user" in j.data)) throw new Error("Invalid Twitch response");
  const user = j.data.user;
  const stream = user?.stream ?? null;

  return {
    exists: !!user,
    live: !!stream,
    streamId: stream?.id ? String(stream.id) : null,
    createdAt: stream?.createdAt || null
  };
}

async function checkChannels(channels) {
  const out = new Map();

  // Cloudflare Free allows up to 6 simultaneous outgoing connections.
  for (let i = 0; i < channels.length; i += 6) {
    const chunk = channels.slice(i, i + 6);
    const results = await Promise.allSettled(chunk.map(checkOne));

    for (let n = 0; n < chunk.length; n++) {
      const channel = chunk[n];
      const result = results[n];
      out.set(
        channel,
        result.status === "fulfilled"
          ? { ok: true, ...result.value }
          : { ok: false, error: String(result.reason?.message || result.reason || "unknown error") }
      );
    }
  }

  return out;
}

function stateKey(channel) {
  return `channel:${channel}`;
}

async function loadState(env, channel) {
  return await env.STATE.get(stateKey(channel), { type: "json" });
}

async function saveState(env, channel, value) {
  await env.STATE.put(stateKey(channel), JSON.stringify(value));
}

async function sendDiscord(env, title, body, mention = false) {
  const webhook = String(env.DISCORD_WEBHOOK_URL || "").trim();
  if (!webhook)
    throw new Error("DISCORD_WEBHOOK_URL secret is missing");

  const userId = String(env.DISCORD_USER_ID || "").trim();
  const prefix = mention && userId ? `<@${userId}> ` : "";

  const payload = {
    username: "StreakWatch Sentinel",
    content: `${prefix}${title}\n${body}`,
    allowed_mentions: userId ? { users: [userId] } : { parse: [] }
  };

  const r = await fetch(webhook, {
    method: "POST",
    signal: AbortSignal.timeout(12000),
    redirect: "error",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload)
  });

  if (!r.ok)
    throw new Error(`Discord webhook HTTP ${r.status}`);
}

async function runMonitor(env) {
  const channels = configuredChannels(env);
  if (!channels.length)
    return { ok: false, message: "No CHANNELS configured" };

  const results = await checkChannels(channels);
  const now = new Date().toISOString();
  let liveCount = 0;
  let changed = 0;
  let errors = 0;

  for (const channel of channels) {
    const current = results.get(channel);

    if (!current?.ok) {
      errors++;
      continue;
    }

    if (current.live) liveCount++;

    try {
    const previous = await loadState(env, channel);
    const prevLive = previous?.live === true;
    const prevStreamId = previous?.streamId ? String(previous.streamId) : null;

    const becameLive =
      current.live &&
      (!prevLive || (current.streamId && prevStreamId && current.streamId !== prevStreamId));

    const becameOffline = !current.live && prevLive;

    if (becameLive) {
      changed++;
      await sendDiscord(
        env,
        `🔴 **${channel} is LIVE**`,
        `https://www.twitch.tv/${channel}\nRemote Sentinel detected a new live broadcast.`,
        true
      );
    } else if (becameOffline && String(env.NOTIFY_OFFLINE || "true").toLowerCase() === "true") {
      changed++;
      await sendDiscord(
        env,
        `⚫ **${channel} went OFFLINE**`,
        `https://www.twitch.tv/${channel}`,
        false
      );
    }

    await saveState(env, channel, {
      live: current.live,
      streamId: current.streamId,
      createdAt: current.createdAt,
      checkedAt: now
    });
    } catch { errors++; }
  }

  await env.STATE.put("sentinel:last-run", JSON.stringify({
    checkedAt: now,
    channels: channels.length,
    live: liveCount,
    changed,
    errors
  }));

  return { ok: true, checkedAt: now, channels: channels.length, live: liveCount, changed, errors };
}

export default {
  async scheduled(controller, env, ctx) {
    ctx.waitUntil(runMonitor(env));
  },

  async fetch(request, env) {
    const url = new URL(request.url);

    // Health/status endpoint. No webhook secret is ever returned.
    if (url.pathname === "/" || url.pathname === "/health") {
      const last = await env.STATE.get("sentinel:last-run", { type: "json" });
      return Response.json({
        service: "StreakWatch Remote Sentinel",
        purpose: "LIVE detection + Discord notification only",
        configuredChannels: configuredChannels(env).length,
        lastRun: last || null
      });
    }

    // Manual check can be protected with STATUS_TOKEN.
    if (url.pathname === "/run") {
      if (request.method !== "POST") return new Response("Method not allowed", { status: 405 });
      const wanted = String(env.STATUS_TOKEN || "");
      const supplied = request.headers.get("Authorization") || "";
      if (!wanted || supplied !== `Bearer ${wanted}`)
        return new Response("Unauthorized", { status: 401 });

      return Response.json(await runMonitor(env));
    }

    return new Response("Not found", { status: 404 });
  }
};
