# Recorded validation and limitations

[Back to project](../README.md)

Evidence basis: private Java CI/CD closure and operations record and private Jenkins/GitLab master implementation runbook dated December 24, 2026. Tests were recorded from Richard's supplied console output and screenshots, not independently rerun during public package preparation.

| Date | Milestone | Recorded evidence |
|---|---|---|
| Dec 21 | Webhook and status | HTTP 200 and push-triggered build; external GitLab pipeline #2 passed, Jenkins #7 succeeded |
| Dec 23 | Dedicated staging access | SSH test confirmed Java runtime and writable release directory |
| Dec 23 | Syntax guard | Build #10 stopped before deploy due to CRLF |
| Dec 23 | First deployment | Build #11: hash verified, health passed, SUCCESS |
| Dec 24 | Versioned release | Build #12 active, build #11 retained, /version returned 1.1.0 |
| Dec 24 | Controlled failed release | Build #13: hash verified, unhealthy candidate, rollback to build #12, FAILURE |
| Dec 24 | Independent recovery check | Active release build #12; service active; /health OK; version 1.1.0 |
| Dec 24 | Corrected deployment | Build #14 SUCCESS, active release build #14 |
| Dec 24 | Actual VM reboot | Uptime 4 minutes; service enabled and active; build #14 retained; health OK; version 1.1.0 |

All observations concern the recorded lab environment only. Times, raw output, real internal identifiers and original screenshots are omitted.

## Boundaries

- The smoke test and expected HTTP responses are limited validations, not a comprehensive functional test suite.
- Controlled candidate health failure was tested. First-deployment failure without a prior release, sudden power loss, interruption during activation and failed rollback were not deliberately exercised.
- No zero-downtime or high availability guarantee.
- Automatic release cleanup and retention are deferred.
- Full GitLab restore and current integrated Jenkins/GitLab disaster recovery are distinct infrastructure tasks.
- Earlier API token revocation and original SSH key retention require private verification.
- Reference source, pipeline and deployment script in this repository have been sanitized; they are not byte-for-byte exports and are not asserted to have been deployed.
