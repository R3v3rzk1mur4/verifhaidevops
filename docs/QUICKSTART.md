# VerifhaiDevOps Quick Start

Get HAIAMM security maturity tracking in your repo in 5 minutes.

## Prerequisites

- Git repository
- GitHub Actions (or other CI)
- `yq` for local testing (optional): `brew install yq`

## Step 1: Copy Templates

```bash
# From VerifhaiDevOps repo
cp -r templates/.verifhai /path/to/your-repo/

# Or download directly
curl -sL https://github.com/your-org/verifhaidevops/releases/latest/download/templates.tar.gz | tar -xz -C /path/to/your-repo/
```

## Step 2: Configure Project

Edit `.verifhai/config.yaml`:

```yaml
version: "1.0"

project:
  name: "My AI Agent"          # Your project name
  type: "agent"                # agent | llm-integration | pipeline
  risk_level: "high"           # low | medium | high | critical

domains:
  - software                   # Start with one domain

settings:
  fail_threshold: 1.0          # CI fails below this score
```

## Step 3: Complete First Assessment

Start with Security Requirements (SR):

```bash
# Edit the file
code .verifhai/assessments/practices/sr.yaml
```

Fill in responses:
- `yes` = Fully implemented (1.0 points)
- `partial` = Partially implemented (0.5 points)
- `no` = Not implemented (0.0 points)
- `na` = Not applicable (excluded)

## Step 4: Add GitHub Action

Copy to `.github/workflows/verifhai.yml`:

```yaml
name: HAIAMM Assessment

on:
  push:
    paths: ['.verifhai/**']
  pull_request:
    paths: ['.verifhai/**']

jobs:
  assess:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: your-org/verifhaidevops@v1
        with:
          generate-scorecard: 'true'
          comment-on-pr: 'true'
```

## Step 5: Commit and Push

```bash
git add .verifhai/ .github/workflows/verifhai.yml
git commit -m "Add HAIAMM security assessment"
git push
```

## What Happens Next

1. **CI validates** your YAML files
2. **Scores calculated** from responses
3. **Scorecard generated** in `.verifhai/scorecards/`
4. **PR comments** show summary
5. **CI fails** if below threshold

## Local Testing

```bash
# Validate YAML
./scripts/validate.sh .verifhai/

# Calculate scores
./scripts/score.sh .verifhai/

# Generate scorecard
./scripts/generate-scorecard.sh .verifhai/

# Check threshold
./scripts/check-threshold.sh .verifhai/ 1.0
```

## Scoring

```
Response  →  Points
───────────────────
yes       →  1.0
partial   →  0.5
no        →  0.0
na        →  excluded

Level 1 (Foundational):    0.5 - 1.4
Level 2 (Comprehensive):   1.5 - 2.4
Level 3 (Industry-Leading): 2.5 - 3.0
```

## Next Steps

1. Complete more practices: TA, SA, ML, ST, IR
2. Add more domains as needed
3. Set up Slack notifications
4. Track progress over time via git history

---

[Full Documentation](../README.md) | [Practice Templates](../templates/.verifhai/assessments/practices/)
