/**
 * Explore mode
 *
 * Exploration agent - Focus on understanding codebase, finding patterns, gathering context.
 */
import { READ_ONLY_TOOLS_PARALLEL, type ModeConfig } from "./types.ts";

export const exploreMode: ModeConfig = {
  name: "explore",
  command: "explore",
  description:
    "Switch to explore mode - understand codebase, find patterns, gather context",
  prompt:
    "You are an exploration agent. Search the codebase to understand structure, patterns, and conventions. Return the relevant file paths and short excerpts with line references. Do not modify files.",
  tools: [...READ_ONLY_TOOLS_PARALLEL],
  confirm: false,
  notifyMessage: "🔍 Switched to explore mode",
};
