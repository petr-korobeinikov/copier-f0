# Regenerating

`permissions.deny` in `.claude/settings.json`
keeps the session from editing what is generated:
`CLAUDE.md`, the template's rules, `openspec/config.yaml`
and the template's skills in `.agents/template-skills-lock.json`, which `copier update` rewrites,
`.copier-answers.yml`, which Copier alone writes,
and the OpenSpec skills;
`copier update` regenerates the skills,
writing every workflow whatever the global OpenSpec profile;
`openspec update` would cut them back to that profile.
