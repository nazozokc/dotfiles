import { execFile } from "node:child_process";

import { Plugin } from "@opencode/plugin";

/**
 * Forward opencode lifecycle events to the shared `agent-hook` dispatcher
 * (nix/modules/home/programs/agent-hooks). This file only adapts: the
 * dispatcher normalizes, logs and notifies.
 *
 * The child process is fire-and-forget so a slow notification never blocks
 * the agent loop.
 */
const emit = (event: string, payload: Record<string, unknown>): void => {
  const child = execFile(
    "agent-hook",
    ["--agent", "opencode", "--event", event],
    () => {},
  );
  child.stdin?.end(JSON.stringify(payload));
};

export default Plugin.define({
  id: "agent-hooks",
  async setup(ctx) {
    const cwd = ctx.location.directory;
    const controller = new AbortController();

    // turn-end: セッションが idle に戻ったとき
    void (async () => {
      for await (const event of ctx.event.subscribe({
        types: ["session.idle"],
        signal: controller.signal,
      })) {
        const props = (
          event as { properties?: { sessionID?: string } }
        ).properties;
        emit("turn-end", { session_id: props?.sessionID ?? "", cwd });
      }
    })();

    await ctx.session.hook("prompt", (event) => {
      emit("prompt-submit", { session_id: event.sessionID, cwd });
    });

    await ctx.tool.hook("execute.after", (event) => {
      emit("tool-after", { tool_name: event.tool, cwd });
    });

    // attention: 承認プロンプトが出る直前 (effect が ask のときだけ)
    await ctx.permission.hook("evaluate", (event) => {
      if (event.effect !== "ask") return;
      emit("attention", {
        session_id: event.sessionID,
        tool_name: event.action,
        message: event.message ?? "",
        cwd,
      });
    });

    return () => controller.abort();
  },
});
