# VerifhaiDevOps Workflow Diagram

## Visual Overview

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                         VERIFHAIDEVOPS GITOPS WORKFLOW                          │
│                   Track & Improve Human-Assisted Intelligence Security          │
└─────────────────────────────────────────────────────────────────────────────────┘

╔═══════════════════════════════════════════════════════════════════════════════════╗
║  1. GITOPS PIPELINE                                                               ║
╠═══════════════════════════════════════════════════════════════════════════════════╣
║                                                                                   ║
║   ┌──────────┐     commits      ┌─────────────────┐    git push    ┌──────────┐  ║
║   │Developer │ ───────────────► │.verifhai/       │ ─────────────► │ CI/CD    │  ║
║   │          │      YAML        │ assessments/    │                │ Pipeline │  ║
║   └──────────┘                  │   sr.yaml       │                └────┬─────┘  ║
║       ▲                         │   ta.yaml       │                     │        ║
║       │                         │   sa.yaml       │                     │        ║
║       │                         │   ...           │                     ▼        ║
╚═══════╪═════════════════════════└─────────────────┘═══════════════════════════════╝
        │
        │
╔═══════╪═══════════════════════════════════════════════════════════════════════════╗
║  2. VALIDATION & SCORING                                                          ║
╠═══════╪═══════════════════════════════════════════════════════════════════════════╣
║       │                              ┌─────────┐                                  ║
║       │                              │validate │                                  ║
║       │                              │  .sh    │                                  ║
║       │                              └────┬────┘                                  ║
║       │                                   │                                       ║
║       │                                   ▼                                       ║
║       │                            ◆ Valid? ◆──────────► ✗ BLOCKED               ║
║       │                                   │ No                                    ║
║       │                              Yes  │                                       ║
║       │                                   ▼                                       ║
║       │                              ┌─────────┐                                  ║
║       │                              │score.sh │  yes=1.0, partial=0.5, no=0.0   ║
║       │                              └────┬────┘                                  ║
║       │                                   │                                       ║
║       │                                   ▼                                       ║
║       │                          ◆ Threshold? ◆────────► ✗ FAIL (below threshold)║
║       │                                   │ No                                    ║
║       │                              Pass │                                       ║
║       │                                   ▼                                       ║
║       │                         ┌──────────────────┐                              ║
║       │                         │generate-scorecard│                              ║
║       │                         │       .sh        │                              ║
║       │                         └────────┬─────────┘                              ║
║       │                                  │                                        ║
║       │                                  ▼                                        ║
║       │                         ┌──────────────────┐                              ║
║       │                         │ ✓ SCORECARDS     │                              ║
║       │                         │   GENERATED      │                              ║
║       │                         │  - latest.md     │                              ║
║       │                         │  - one-pager.md  │                              ║
║       │                         │  - scores.json   │                              ║
║       │                         └────────┬─────────┘                              ║
╚═══════╪══════════════════════════════════╪════════════════════════════════════════╝
        │                                  │
        │                                  │
╔═══════╪══════════════════════════════════╪════════════════════════════════════════╗
║  3. CONTINUOUS IMPROVEMENT LOOP                                                   ║
╠═══════╪══════════════════════════════════╪════════════════════════════════════════╣
║       │                                  │                                        ║
║       │    ┌──────────────┐              │                                        ║
║       │    │   REASSESS   │◄─────────────┼──────────────────────────────┐         ║
║       │    └──────┬───────┘              │                              │         ║
║       │           │                      ▼                              │         ║
║       │           │              ┌───────────────┐                      │         ║
║       │           │              │ IDENTIFY GAPS │                      │         ║
║       │           │              │ from scorecard│                      │         ║
║       │           │              │ "Next Steps"  │                      │         ║
║       │           │              └───────┬───────┘                      │         ║
║       │           │                      │                              │         ║
║       │           │                      ▼                              │         ║
║       └───────────┼──────────────┌───────────────┐                      │         ║
║                   │              │  REMEDIATE    │──────────────────────┘         ║
║                   │              │ Address gaps  │                                ║
║                   │              │ Improve practices                              ║
║                   │              └───────────────┘                                ║
║                   │                                                               ║
║                   └─────────── (New assessment captures improvements) ────────────╝
║                                                                                   ║
╚═══════════════════════════════════════════════════════════════════════════════════╝


╔═══════════════════════════════════════════════════════════════════════════════════╗
║  GIT AS DATABASE                                                                  ║
╠═══════════════════════════════════════════════════════════════════════════════════╣
║                                                                                   ║
║     main ──●────●────●────●────●────●────●────► time                              ║
║            │    │    │    │    │    │    │                                        ║
║           v1   v2   v3   v4   v5   v6   v7                                        ║
║          0.57 0.72 0.89 1.12 1.34 1.56 1.78  ← maturity scores                    ║
║                                                                                   ║
║     • git log  = maturity history (every commit is a checkpoint)                  ║
║     • git diff = what practices changed between assessments                       ║
║     • git blame = who made security decisions and when                            ║
║                                                                                   ║
╚═══════════════════════════════════════════════════════════════════════════════════╝
```

---

## Mermaid Diagram (for rendering)

```mermaid
flowchart TB
    subgraph GitOps["1. GitOps Pipeline"]
        DEV[Developer] -->|commits YAML| YAML[".verifhai/\nassessments/"]
        YAML -->|git push| CICD["CI/CD Pipeline"]
    end

    subgraph Validation["2. Validation & Scoring"]
        CICD --> VAL["validate.sh"]
        VAL --> VALID{Valid?}
        VALID -->|No| BLOCKED["✗ BLOCKED"]
        VALID -->|Yes| SCORE["score.sh"]
        SCORE --> THRESH{Threshold?}
        THRESH -->|Fail| FAIL["✗ FAIL"]
        THRESH -->|Pass| GEN["generate-scorecard.sh"]
        GEN --> CARDS["✓ Scorecards\nGenerated"]
    end

    subgraph Improve["3. Continuous Improvement"]
        CARDS --> GAPS["Identify Gaps"]
        GAPS --> REM["Remediate"]
        REM --> REASSESS["Reassess"]
        REASSESS -->|new assessment| DEV
    end

    subgraph Git["Git as Database"]
        HISTORY["git log = history"]
        DIFF["git diff = changes"]
        BLAME["git blame = decisions"]
    end

    style DEV fill:#FF6B35,stroke:#fff,color:#fff
    style CARDS fill:#00D9FF,stroke:#fff,color:#000
    style BLOCKED fill:#ff4444,stroke:#fff,color:#fff
    style FAIL fill:#ff4444,stroke:#fff,color:#fff
    style VALID fill:#FF6B35,stroke:#fff,color:#fff
    style THRESH fill:#FF6B35,stroke:#fff,color:#fff
```

---

## Workflow Summary

### Three Core Workflows

| Workflow | Description | Components |
|----------|-------------|------------|
| **GitOps Pipeline** | YAML assessments committed to git trigger CI validation | Developer → YAML → Git → CI/CD |
| **Validation & Scoring** | Automated validation, scoring, and report generation | validate.sh → score.sh → generate-scorecard.sh |
| **Continuous Improvement** | Feedback loop for ongoing maturity improvement | Identify Gaps → Remediate → Reassess |

### Key Concept: Git as Database

Every git commit becomes a maturity checkpoint:
- **History**: `git log` shows maturity progression over time
- **Changes**: `git diff` shows what practices improved between assessments
- **Accountability**: `git blame` shows who made security decisions

### Maturity Levels

| Level | Score Range | Description |
|-------|-------------|-------------|
| L0 | < 0.5 | Pre-Foundational |
| L1 | 0.5 - 1.4 | Foundational |
| L2 | 1.5 - 2.4 | Comprehensive |
| L3 | 2.5 - 3.0 | Industry-Leading |

---

*Generated by VerifhaiDevOps - GitOps-native HAI security maturity tracking*
