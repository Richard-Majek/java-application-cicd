# Configuration and prerequisites

[Back to project](../README.md)

The included references are adapted for a separate demonstration environment. No live URL, credential or SSH server key is provided. Do not replay them on the functioning lab.

## Local Java smoke test (requires JDK 21)

```bash
mkdir -p build
javac -d build src/Hello.java
java -cp build Hello
jar --create --file build/hello.jar --main-class Hello -C build Hello.class
java -jar build/hello.jar
```

Expected command-line output: GitLab Jenkins CI/CD successful!

With an available local port, start the reference app using `java -jar build/hello.jar --serve` and inspect `http://127.0.0.1:8081/health` and `/version` from another local terminal. Stop the demonstration process when finished.

## Before any authorized staging demonstration

- Configure a dedicated Jenkins Linux agent with Java 21, Git, SSH, SCP, Bash and SHA-256 utilities.
- Configure the GitLab connection and pipeline SCM using your own private project, authenticated webhook and separate read/status credentials.
- Adapt the example agent label, GitLab connection and SSH credential reference. Supply STAGING_HOST and STAGING_KNOWN_HOSTS privately through the approved Jenkins configuration. Verify the host key independently and protect the known_hosts file.
- Have an authorized administrator create an isolated demo staging environment, dedicated non-administrator deployment account and owned release directory under /opt/java-ci-cd-demo. Configure SSH and verify permissions without exposing keys.
- Inspect the example systemd unit below. The deployment account should only have the specific restart/stop permissions needed for the example service; validate the policy independently with visudo. Do not grant general passwordless sudo.
- Keep access private. Confirm port availability and test in isolation. Review the adapted deployment script before using it anywhere.

## systemd service reference

The [example unit](java-ci-cd-demo.service.example) is a sanitized adaptation of the recorded service. It assumes a dedicated account and valid current release. An authorized administrator must tailor and review it before installation. There is no live service unit or sudoers file included.

## Line-ending rules

The root [.gitattributes](../.gitattributes) records the configuration used to normalize Bash and Jenkinsfile line endings. It helps prevent recurrence of the historical CRLF failure.
