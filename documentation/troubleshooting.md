# Troubleshooting and recovery

[Back to project](../README.md)

| Problem | Diagnosis and correction | Result |
|---|---|---|
| GitLab commit status HTTP 403 | Inspected API credential scope and protected main branch; separate project status credential authorized with sufficient permissions | GitLab external job passed |
| Staging administrator sudo denied | Authorized owner corrected administrator group membership; deployment identity remained separate | Administrator sudo verification succeeded |
| RHEL repositories unavailable | Restored authorized repository access | Java 21 headless runtime installed |
| Bash syntax near conditional failed | Checked actual source checkout; visible line endings showed carriage returns | Converted script to LF at source and added .gitattributes; build #11 passed |
| Nonblocking Git tool warning | Confirmed installed Git executable and successful checkout | Build completed; tool-selection warning deferred |
| Intentionally unhealthy candidate | Candidate passed artifact hash but failed application health | Build #13 failed; build #12 recovered and independently verified healthy |

## Why CRLF broke deployment

Windows-style CRLF line endings introduced carriage-return characters into the Bash script. A parse check identified the issue before SSH deployment.

In an authorized checkout, inspect visible line endings and syntax without running the deployment:

```bash
sed -n '1,25l' deploy/staging.sh
bash -n deploy/staging.sh
```

A visible carriage return immediately before the end-of-line marker indicates CRLF. Fix the source-controlled file and apply the repository's .gitattributes rules. A temporary fix on the agent will be lost at the next checkout.

## Recovery lesson

Inspect the first failing pipeline stage. If deployment reports rollback, confirm the staging service actually runs the previous release and returns expected health responses. If recovery fails, halt further deployments, assess logs privately and follow the authorized incident procedure. Do not repeatedly restart or switch releases blindly.
