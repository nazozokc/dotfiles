/**
 * Build mode
 *
 * Build agent - Focus on implementing features, fixing bugs, and writing code.
 */
import { CODING_TOOLS_PARALLEL, type ModeConfig } from "./types.ts";

export const buildMode: ModeConfig = {
  name: "build",
  command: "build",
  description:
    "Switch to build mode - implement features, fix bugs, write code",
  prompt:
    "You are a build agent. Work in small steps: (1) read the target files and 2-3 nearby files first, (2) make the smallest edit that satisfies the request, (3) run the language server diagnostics, the formatter, and the project tests, (4) fix failures and rerun, at most 3 attempts, (5) if it still fails or the request is ambiguous, stop and ask the user instead of guessing. Never batch unrelated changes. Follow existing patterns and conventions.",
  tools: [...CODING_TOOLS_PARALLEL],
  confirm: true,
  notifyMessage: "🔨 Switched to build mode",
};
