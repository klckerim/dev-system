---
paths: ".claude/rules/**"
---

# Project rules

Put project-specific rules here, one topic per file. Scope a rule to files with frontmatter:

```markdown
---
paths: "src/**/*.cs"
---
- Domain classes never reference infrastructure namespaces.
```

Rules without `paths` load in every session, so keep them short.
