# Open Quality skills

Three agent skills, each a folder with one `SKILL.md` in the [agentskills.io](https://agentskills.io) format.

| Skill | Use it to | Works in |
|---|---|---|
| `find-a-measure` | Find a measure and explain its logic, terms and known issues | Databricks or a coding agent |
| `load-value-sets` | Get the value sets with your own VSAC account | List in Databricks, download from a clone |
| `run-a-measure` | Run a measure on test patients and read the result | A coding agent with a local clone |

To install them in Claude Code, copy the folders into `~/.claude/skills/`. To add the MCP server:

```text
claude mcp add --transport http openquality https://openquality.us/mcp
```
