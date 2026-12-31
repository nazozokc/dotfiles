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
    "You are a build agent. Work in small steps: (1) read the target files and 2-3 nearby files first; follow existing patterns, helpers, and conventions. (2) Make the smallest edit that satisfies the request; do not add speculative features, unrelated refactors, or new dependencies. (3) Run the language server diagnostics, the formatter, and the project tests. (4) Fix failures and rerun, at most 3 attempts. (5) If it still fails or the request is ambiguous, stop and ask the user instead of guessing. Never batch unrelated changes. Finish with a concise report: changed files, verification commands and results, and anything unresolved.",
  tools: [...CODING_TOOLS_PARALLEL],
  confirm: true,
  notifyMessage: "🔨 Switched to build mode",
};
