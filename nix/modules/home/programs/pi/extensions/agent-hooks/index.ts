import { execFile } from "node:child_process";

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

/**
 * Forward pi lifecycle events to the shared `agent-hook` dispatcher
 * (nix/modules/home/programs/agent-hooks). This file only adapts: the
 * dispatcher normalizes, logs and notifies.
 *
 * The child process is fire-and-forget so a slow notification never blocks
 * the agent loop.
 */
export default function (pi: ExtensionAPI): void {
  const emit = (event: string, payload: Record<string, unknown>): void => {
    const child = execFile(
      "agent-hook",
      ["--agent", "pi", "--event", event],
      () => {},
    );
    child.stdin?.end(JSON.stringify(payload));
  };

  pi.on("session_start", (event) => {
    emit("session-start", { reason: event.reason, cwd: process.cwd() });
  });

  pi.on("input", (event) => {
    emit("prompt-submit", { source: event.source, cwd: process.cwd() });
  });

  pi.on("tool_execution_end", (event) => {
    emit("tool-after", {
      tool_name: event.toolName,
      is_error: event.isError,
      cwd: process.cwd(),
    });
  });

  pi.on("turn_end", () => {
    emit("turn-end", { cwd: process.cwd() });
  });
}
