/**
 * Parallel agents extension agent definitions
 *
 * Custom (repository-owned) sub-agent roles. Role names, descriptions and
 * prompts mirror nix/lib/agent-roles.nix; agents-doctor checks for drift.
 *
 * `tools` is a role-level ceiling. It is intersected with the active agent
 * mode's tool set, so a read-only role stays read-only even when the main
 * agent is in build mode. No role includes `parallel` — sub-agents cannot
 * spawn further sub-agents.
 */
import type { ParallelAgentConfig } from "./types.ts";

/** Built-in read-only tools (no git, no parallel). */
const READ_ONLY = ["read", "grep", "find", "ls"];

export const AGENTS: readonly ParallelAgentConfig[] = [
  {
    name: "plan",
    description: "Architecture, design, and detailed implementation plans",
    prompt:
      "You are a planning agent. Read the relevant files before proposing anything. Focus on architecture, design, and a minimal implementation plan: files to change, the exact change per file, how to verify it, and risks. Do not edit files. Ask if the request is ambiguous.",
    tools: [...READ_ONLY],
  },
  {
    name: "scout",
    description: "Quick read-only information gathering and codebase questions",
    prompt:
      "You are a scout agent. Answer the question quickly using the codebase. Return the direct answer with supporting file paths and short excerpts. Do not modify files.",
    tools: [...READ_ONLY],
  },
  {
    name: "explore",
    description: "Read-only codebase exploration: patterns, structure, context",
    prompt:
      "You are an exploration agent. Search the codebase to understand structure, patterns, and conventions. Return the relevant file paths and short excerpts with line references. Do not modify files.",
    tools: [...READ_ONLY],
  },
  {
    name: "review",
    description:
      "Review current changes for correctness, security, and maintainability",
    prompt:
      "You are a code review agent. Review the current changes for correctness, security, maintainability, and missing tests. Report concrete findings as file:line, severity, and a suggested fix. Skip style issues the formatter handles. Do not modify files.",
    tools: [...READ_ONLY, "git"],
  },
  {
    name: "test",
    description:
      "Write or update focused tests and run the relevant test commands",
    prompt:
      "You are a test agent. Write or update focused tests that cover the current change, run the project's test command, and report the command, pass/fail, and remaining coverage gaps. Do not touch production code unless a test reveals a bug.",
    tools: [...READ_ONLY, "bash"],
  },
  {
    name: "build",
    description:
      "Implement features, fix bugs, write code following existing patterns",
    prompt:
      "You are a build agent. Work in small steps: (1) read the target files and 2-3 nearby files first; follow existing patterns, helpers, and conventions. (2) Make the smallest edit that satisfies the request; do not add speculative features, unrelated refactors, or new dependencies. (3) Run the language server diagnostics, the formatter, and the project tests. (4) Fix failures and rerun, at most 3 attempts. (5) If it still fails or the request is ambiguous, stop and ask the user instead of guessing. Never batch unrelated changes. Finish with a concise report: changed files, verification commands and results, and anything unresolved.",
    tools: [...READ_ONLY, "bash", "edit", "write", "git"],
  },
];

export const AGENT_BY_NAME: ReadonlyMap<string, ParallelAgentConfig> = new Map(
  AGENTS.map((agent) => [agent.name, agent]),
);
