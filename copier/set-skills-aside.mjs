// https://copier.readthedocs.io/en/stable/configuring/#migrations

// A project's lock used to name every skill of petr-korobeinikov/skills; the template's names a few.
// Merged by Copier, the two would conflict, so the new lock waits in .git for bring-skills-back.sh.
import { execFileSync } from "node:child_process";
import { existsSync, readFileSync, rmSync, writeFileSync } from "node:fs";

const lockPath = "skills-lock.json";
const git = (...args) => execFileSync("git", args, { encoding: "utf8" }).trim();
const readLock = (path) => JSON.parse(readFileSync(path, "utf8"));

function isOurs([, skill]) {
  return skill.source === "petr-korobeinikov/skills";
}

function removeFromDisk([name]) {
  for (const folder of [".agents/skills", ".claude/skills"]) {
    rmSync(`${folder}/${name}`, { recursive: true, force: true });
  }
}

function writeWaitingLock(own) {
  const lock = readLock(new URL("../template/.agents/template-skills-lock.json", import.meta.url));
  const skills = [...own, ...Object.entries(lock.skills)].sort(([a], [b]) => (a < b ? -1 : 1));
  const path = git("rev-parse", "--git-path", "copier-skills-lock.json");
  writeFileSync(path, `${JSON.stringify({ ...lock, skills: Object.fromEntries(skills) }, null, 2)}\n`);
}

if (existsSync(lockPath)) {
  const skills = Object.entries(readLock(lockPath).skills);
  writeWaitingLock(skills.filter((skill) => !isOurs(skill)));
  skills.filter(isOurs).forEach(removeFromDisk);
  git("rm", "--quiet", "--force", "--ignore-unmatch", lockPath);
  rmSync(lockPath, { force: true });
}
