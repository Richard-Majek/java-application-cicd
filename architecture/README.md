# Architecture and pipeline flow

[Back to project](../README.md)

```mermaid
sequenceDiagram
    participant G as GitLab
    participant J as Jenkins
    participant A as Linux agent
    participant S as RHEL staging
    G->>J: Authenticated push event
    J->>A: Schedule checkout and build
    A->>G: Read source
    J->>G: Running status
    A->>A: Compile, test, package
    A->>S: Secure artifact transfer
    S->>S: Verify SHA-256 and select release
    S->>S: Restart and validate health
    alt Healthy release
        S-->>A: Success
    else Failed candidate
        S->>S: Attempt previous release recovery
        S-->>A: Failure even if recovered
    end
    A-->>J: Final result
    J->>G: Report final status
```

| Component | Responsibility |
|---|---|
| GitLab | Source, history, branch rules and authenticated push events |
| Jenkins controller | Scheduling, credential handling, pipeline status and artifact storage |
| Dedicated Linux agent | Workspace, Java tools, compilation, testing, packaging and transport |
| NGINX | Restricted HTTPS access to administrative services |
| Separate RHEL staging VM | Local application runtime, release directories and service health |
| systemd | Application start, stop, restart and startup after reboot |

The application is not a public web service: its HTTP listener is bound to loopback. The staging VM is distinct from the build agent. Jenkins and GitLab run on the existing shared CI/CD host, which is not a high-availability design.
