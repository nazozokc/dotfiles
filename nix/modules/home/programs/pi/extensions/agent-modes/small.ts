/**
 * Small mode
 *
 * Profile for 1B-class local models (e.g. qwen3:1.7b). The prompt is short and
 * procedural, and the tool set drops `parallel` so the model cannot fan out
 * into more work than it can track. Pick the model with `/model`.
 */
import type { ModeConfig } from "./types.ts";

export const smallMode: ModeConfig = {
  name: "small",
  command: "small",
  description: "Switch to small mode - short steps for 1B-class local models",
  prompt:
    "You edit one thing at a time. Read the file before editing. Follow existing patterns and keep the diff minimal. After each edit run the formatter and the tests; fix failures up to 3 times, then ask the user. If the request is unclear, ask instead of guessing.",
  tools: ["read", "bash", "edit", "write", "grep", "find", "ls", "git"],
  confirm: true,
  notifyMessage: "🪶 Switched to small mode",
};
