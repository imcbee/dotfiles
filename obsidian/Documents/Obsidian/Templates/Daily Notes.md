---
type: daily-notes
tags: [daily-notes, "{{year}}-quarter-{{quarter}}"]
date: "{{title}}"
created: "{{date}}"
aliases:
  - "{{long_alias}}"
  - "{{short_alias}}"
---

# {{title}} Notes

<< [[{{yesterday}}]] | [[{{tomorrow}}]] >>

{{vod}}

---

### Tasks

```tasks
not done
tags do not include #OMS-TASK
path does not include OMS/
```

### Articles to Read

```dataview
table read
where type="read" and read=false
```

### [[Reminders]]

```dataviewjs
dv.pagePaths('"OMS/Reminders"').forEach( line => {
 dv.paragraph("![["+line+"]]")
})
```

---

## Standups

### [[OMS Core Daily Standup]] [[API-TEAM-3]]

| Person             | Round 1 | Blockers | Round 2 |
| ------------------ | ------- | -------- | ------- |
| [[Ian McBee]]      |         |          |         |
| [[Isaac Peterson]] |         |          |         |
| [[Justin Hahn]]    |         |          |         |
| [[Dayo Aworunse]]  |         |          |         |
| [[Steven Glintz]]  |         |          |         |

### [[ATOMS "Standup of Standups"]]

---
