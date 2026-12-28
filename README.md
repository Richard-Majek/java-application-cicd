# Automated Java Application CI/CD Pipeline

**Richard Majek | Self-hosted enterprise-style infrastructure lab | December 2026**

An end-to-end software delivery case study demonstrating automated Java compilation, testing, packaging, versioned staging deployment, artifact integrity verification, application health monitoring, rollback and reboot recovery using GitLab, Jenkins and RHEL.

[Professional portfolio](https://richardmajek.com) · [LinkedIn](https://www.linkedin.com/in/richardmajek) · [Jenkins and GitLab infrastructure](https://github.com/Richard-Majek/jenkins-gitlab-infrastructure) · [NGINX reverse proxy](https://github.com/Richard-Majek/nginx-reverse-proxy)

## Project at a glance

| Area | Implementation |
|---|---|
| Source control | Private self-hosted GitLab repository; authenticated push webhook |
| Orchestration | Jenkins pipeline from SCM; dedicated Linux build agent |
| Build and test | Java 21 JDK, javac compilation and command-line smoke test |
| Package | Executable JAR, archived and fingerprinted by Jenkins |
| Deployment | SSH/SCP to a separate RHEL 8.10 staging VM; pinned SSH host key |
| Integrity | SHA-256 verification before activating a release |
| Release management | Build-numbered directories; current symlink selects active release |
| Runtime | systemd-managed Java HTTP service; loopback-only listener |
| Resilience | Health validation, controlled rollback and verified startup after reboot |

This independent lab is not an employer production environment. The source and configuration files here are sanitized references based on the recorded implementation; they are not the exact private repository export.

## Architecture

```mermaid
flowchart TD
  G["GitLab: main branch"] -->|Authenticated push| J["Jenkins controller"]
  J --> A["Dedicated Linux build agent"]
  A --> C["Checkout → compile → smoke test"]
  C --> P["Package JAR and archive artifact"]
  P -->|SSH / SCP with pinned host key| S["Separate RHEL staging VM"]
  S --> V["Verify SHA-256 → activate candidate → restart service"]
  V --> H{"Expected health responses?"}
  H -->|Yes| OK["Deployment succeeds"]
  H -->|No| RB["Attempt rollback to previous release"]
  RB --> F["Mark attempted deployment failed"]
  OK --> R["Report result to GitLab"]
  F --> R
```

## What I implemented

- Configured authenticated, push-triggered Jenkins builds with GitLab commit-status reporting.
- Compiled and tested a Java application on a dedicated agent, packaged an executable JAR and archived the artifact.
- Prepared a separate RHEL staging VM with Java runtime and a restricted deployment identity.
- Verified artifact checksums on staging before activation; retained each build as a versioned release.
- Used a symbolic link to select the active release and systemd to control application lifecycle.
- Implemented bounded health-check retries, tested recovery to a previous healthy release and kept the unsuccessful candidate recorded as a failed Jenkins build.
- Fixed a deployment-script failure caused by CRLF line endings at the source repository.
- Verified automatic application startup after an actual staging VM reboot.

## Recorded validation

| Test | Observed result |
|---|---|
| GitLab webhook | HTTP 200 and automatic push-triggered Jenkins job |
| Commit status | GitLab external pipeline #2 passed; Jenkins build #7 succeeded |
| Build #10 | Syntax validation prevented malformed CRLF script from deploying |
| Build #11 | First automated deployment succeeded; checksum and health passed |
| Build #12 | New healthy version deployed; build #11 retained |
| Build #13 | Deliberately unhealthy candidate failed; build #12 restored and independently verified healthy |
| Build #14 | Corrected source deployed successfully; active release switched to build #14 |
| Staging reboot | Service enabled and active; build #14 preserved; health OK; version 1.1.0 |

Build #13 was a successful **recovery test**, not a successful candidate deployment. The pipeline intentionally returned failure after rollback so GitLab and Jenkins reflected the failed release attempt accurately.

## Explore the project

- [Architecture and pipeline flow](architecture/README.md)
- [Pipeline stages and deployment lifecycle](documentation/implementation.md)
- [Troubleshooting and recovery](documentation/troubleshooting.md)
- [Recorded validation and limitations](documentation/validation.md)
- [Java application source reference](src/Hello.java)
- [Sanitized Jenkinsfile reference](Jenkinsfile)
- [Sanitized deployment script reference](deploy/staging.sh)
- [Configuration and prerequisites](configurations/README.md)
- [Screenshot publication checklist](screenshots/README.md)

## Security and scope

Private addresses, management hostnames, real credential identifiers, SSH public/private key material, raw logs and original infrastructure configurations have been omitted. The public examples use demonstration names and require authorized local setup before deployment. They do not connect to the live lab.

No zero-downtime deployment, production availability guarantee, full functional test suite or crash-safe release switching is claimed. The private runbook and live source remain authoritative.
