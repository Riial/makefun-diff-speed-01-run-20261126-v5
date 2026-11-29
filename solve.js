import { createRequire } from "node:module";
const require = createRequire(import.meta.url);
const { run: nativeRun } = require("./diff.node");

// Contract (from main.ts): run(input) where input is { old, new } and the
// return value is the makefun-diff/1 patch string for that pair.
export function run(input) {
  return nativeRun({ old: input.old, new: input.new });
}
