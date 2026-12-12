# Regenerating

`permissions.deny` in `.claude/settings.json`
keeps the session from editing what is generated:
`CLAUDE.md` and the template's rules, which `copier update` rewrites,
and the OpenSpec skills;
`copier update` regenerates the skills,
writing every workflow whatever the global OpenSpec profile;
`openspec update` would cut them back to that profile.
