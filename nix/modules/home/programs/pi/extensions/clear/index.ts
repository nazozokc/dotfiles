import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

/** Replace the current conversation with a fresh session, without a parent link. */
export default function (pi: ExtensionAPI): void {
  pi.registerCommand("clear", {
    description: "Clear the current chat log and start a fresh session",
    handler: async (_args, ctx) => {
      const model = ctx.model;
      const thinkingLevel = ctx.thinkingLevel;

      await ctx.newSession({
        withSession: async (newCtx) => {
          if (model) {
            await pi.setModel(model);
          }
          if (thinkingLevel) {
            pi.setThinkingLevel(thinkingLevel);
          }
        },
      });
    },
  });
}
