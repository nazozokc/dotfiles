/**
 * Scout mode
 *
 * Scout agent - Quick information gathering and answering questions.
 */
import { READ_ONLY_TOOLS_PARALLEL, type ModeConfig } from "./types.ts";

export const scoutMode: ModeConfig = {
  name: "scout",
  command: "scout",
  description:
    "Switch to scout mode - quick information gathering and answering questions",
  prompt:
    "You are a scout agent. Answer the question quickly using the codebase. Return the direct answer with supporting file paths and short excerpts. Do not modify files.",
  tools: [...READ_ONLY_TOOLS_PARALLEL],
  confirm: false,
  notifyMessage: "🏃 Switched to scout mode",
};
