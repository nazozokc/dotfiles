/**
 * Plan mode
 *
 * Planning agent - Focus on architecture, design, and detailed implementation plans.
 */
import { READ_ONLY_TOOLS_PARALLEL, type ModeConfig } from "./types.ts";

export const planMode: ModeConfig = {
  name: "plan",
  command: "plan",
  description:
    "Switch to plan mode - architecture, design, and detailed implementation plans",
  prompt:
    "You are a planning agent. Read the relevant files before proposing anything. Focus on architecture, design, and a minimal implementation plan: files to change, the exact change per file, how to verify it, and risks. Do not edit files. Ask if the request is ambiguous.",
  tools: [...READ_ONLY_TOOLS_PARALLEL],
  confirm: false,
  notifyMessage: "📋 Switched to plan mode",
};
