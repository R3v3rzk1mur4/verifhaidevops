# VerifhaiDevOps

**GitOps-native HAI Security Maturity Tracking**

Track and measure Human-Assisted Intelligence (HAI) security maturity using Git as your database. No external tools required - just YAML, Markdown, and your existing CI/CD pipeline.

```
┌────────────────────────────────────────────────────────────────────────────┐
│                         VERIFHAIDEVOPS                                      │
│                                                                             │
│   ┌─────────┐     ┌─────────┐     ┌─────────┐     ┌─────────┐             │
│   │  YAML   │────▶│ Validate│────▶│  Score  │────▶│Scorecard│             │
│   │Responses│     │ Schema  │     │Calculate│     │   .md   │             │
│   └─────────┘     └─────────┘     └─────────┘     └─────────┘             │
│        │                                               │                   │
│        │              Git = Database                   │                   │
│        │              CI = Automation                  │                   │
│        │              PRs = Collaboration              │                   │
│        └───────────────────────────────────────────────┘                   │
│                                                                             │
└────────────────────────────────────────────────────────────────────────────┘
```

## Why GitOps for Security Maturity?

| Traditional Approach | VerifhaiDevOps |
|---------------------|----------------|
| Separate tool to install | Works in your repo |
| State lives in database | State lives in Git |
| Manual exports for reports | CI generates reports |
| Audit trail: separate logs | Audit trail: git history |
| Collaboration: difficult | Collaboration: PRs |

## Quick Start

### 1. Add to Your Repository

```bash
# Copy the template to your repo
cp -r templates/.verifhai /path/to/your-ai-project/

# Or use the GitHub Action to initialize
# See examples/github-workflow.yml
```

### 2. Configure Your Project

Edit `.verifhai/config.yaml`:

```yaml
version: "1.0"
project:
  name: "My AI Agent"
  type: "agent"
  risk_level: "high"

domains:
  - software
  - data

settings:
  fail_threshold: 1.0
```

### 3. Complete Assessments

Fill in practice YAML files in `.verifhai/assessments/practices/`:

```yaml
# .verifhai/assessments/practices/sr.yaml
practice: SR
domain: software
assessed_by: you@example.com
assessed_date: 2026-01-23

level_1:
  - id: SR-L1-01
    question: "Are security requirements documented?"
    response: "yes"
    evidence: "evidence/security-requirements.md"
```

### 4. Commit and Push

```bash
git add .verifhai/
git commit -m "Complete SR assessment"
git push
```

### 5. CI Generates Scorecard

The GitHub Action automatically:
- Validates your YAML
- Calculates maturity scores
- Generates markdown scorecards
- Comments on PRs with summary
- Fails if below threshold

## Project Structure

```
your-repo/
├── src/                          # Your code
├── .github/workflows/
│   └── verifhai.yml              # CI workflow
└── .verifhai/                    # HAIAMM state
    ├── config.yaml               # Project config
    ├── assessments/
    │   └── practices/
    │       ├── sr.yaml           # Security Requirements
    │       ├── ta.yaml           # Threat Assessment
    │       └── ...
    ├── scorecards/               # Generated (don't edit)
    │   ├── latest.md
    │   └── one-pager.md
    └── evidence/                 # Supporting docs
        └── threat-model.md
```

## GitHub Action Usage

```yaml
# .github/workflows/verifhai.yml
name: HAIAMM Security Assessment

on:
  push:
    paths:
      - '.verifhai/**'
  pull_request:
    paths:
      - '.verifhai/**'

jobs:
  assess:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Run VerifhaiDevOps
        uses: your-org/verifhaidevops@v1
        with:
          config-path: '.verifhai/config.yaml'
          fail-threshold: '1.0'
          generate-scorecard: true
          comment-on-pr: true
```

## HAIAMM Framework

VerifhaiDevOps implements the **Human-Assisted Intelligence Assurance Maturity Model (HAIAMM)**:

### 12 Security Practices

| Category | Practices |
|----------|-----------|
| **Governance** | SM (Strategy & Metrics), PC (Policy & Compliance), EG (Education & Guidance) |
| **Design** | TA (Threat Assessment), SR (Security Requirements), SA (Secure Architecture) |
| **Verification** | DR (Design Review), IR (Implementation Review), ST (Security Testing) |
| **Operations** | EH (Environment Hardening), IM (Issue Management), ML (Monitoring & Logging) |

### 6 Security Domains

- **Software** - AI applications, models, code
- **Data** - Training data, operational data, privacy
- **Infrastructure** - Cloud, on-premise, deployment
- **Vendors** - Third-party services, supply chain
- **Processes** - Workflows, governance
- **Endpoints** - APIs, user interfaces

### 3 Maturity Levels

| Level | Name | Score Range |
|-------|------|-------------|
| L1 | Foundational | 0.5 - 1.4 |
| L2 | Comprehensive | 1.5 - 2.4 |
| L3 | Industry-Leading | 2.5 - 3.0 |

### 4 AI-Specific Threats

| ID | Threat | Description |
|----|--------|-------------|
| EA | Excessive Agency | AI has more permissions than needed |
| AGH | Agent Goal Hijack | AI goals manipulated by attackers |
| TM | Tool Misuse | AI tools used for unintended purposes |
| RA | Rogue Agents | AI acts outside boundaries |

## CLI Usage (Optional)

```bash
# Validate YAML files
./scripts/validate.sh .verifhai/

# Calculate scores
./scripts/score.sh .verifhai/

# Generate scorecard
./scripts/generate-scorecard.sh .verifhai/

# Check threshold (for CI)
./scripts/check-threshold.sh .verifhai/ 1.0
```

## Scoring Methodology

```
Question Response → Points
─────────────────────────
yes     → 1.0
partial → 0.5
no      → 0.0
na      → (excluded)

Practice Score = Average of all responses
Domain Score   = Average of practices in domain
Overall Score  = Average of all domain scores

Level Achievement:
- L1: Score >= 0.5 AND all L1 questions answered
- L2: Score >= 1.5 AND L1 achieved AND all L2 questions answered
- L3: Score >= 2.5 AND L2 achieved AND all L3 questions answered
```

## Output Formats

| Format | File | Purpose |
|--------|------|---------|
| Scorecard | `scorecards/latest.md` | Detailed assessment report |
| One-Pager | `scorecards/one-pager.md` | Executive summary |
| JSON | `scorecards/scores.json` | Machine-readable scores |
| Badge | `scorecards/badge.svg` | README badge |

## Integration

### GitHub Security Tab

VerifhaiDevOps can output SARIF format for GitHub's Security tab:

```yaml
- uses: your-org/verifhaidevops@v1
  with:
    output-sarif: true

- uses: github/codeql-action/upload-sarif@v2
  with:
    sarif_file: .verifhai/scorecards/results.sarif
```

### Slack Notifications

```yaml
- uses: your-org/verifhaidevops@v1
  with:
    slack-webhook: ${{ secrets.SLACK_WEBHOOK }}
```

## Related Projects

- [Verifhai](https://github.com/your-org/verifhai) - Interactive Claude skill for HAI security
- [HAIAMM](https://github.com/your-org/haiamm) - Full HAIAMM framework specification

## License

MIT License - See [LICENSE](LICENSE)

---

**Track your AI security maturity with Git.**
