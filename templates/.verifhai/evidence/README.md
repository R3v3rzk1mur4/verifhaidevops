# Evidence Directory

Store supporting documentation for your HAIAMM assessments here.

## Suggested Files

- `threat-model.md` - Threat model documentation
- `security-requirements.md` - CAN/CANNOT/MUST security requirements
- `architecture-review.md` - Security architecture documentation
- `test-results/` - Security testing results

## Linking Evidence

Reference evidence files in your assessment YAML:

```yaml
level_1:
  - id: SR-L1-01
    question: "Are security requirements documented?"
    response: "yes"
    evidence: "evidence/security-requirements.md"  # Link to this directory
```

## Version Control

All evidence is version controlled with your assessments, providing:
- Complete audit trail
- Change history
- Review via PRs
