# Pipeline stages and deployment lifecycle

[Back to project](../README.md)

## CI stages

| Stage | Purpose | Representative implementation |
|---|---|---|
| Checkout | Retrieve GitLab revision in clean workspace | checkout scm |
| Environment Check | Verify runtime, compiler and Git | java -version, javac -version, git --version |
| Build | Compile Java source | javac -d build src/Hello.java |
| Test | Assert expected command-line output | java -cp build Hello |
| Package | Create executable JAR and archive | jar --create; archiveArtifacts with fingerprint |
| Deploy | Syntax-check script, load scoped SSH credential and transfer | bash -n, sshagent, SCP |
| Post actions | Report result to GitLab | updateGitlabCommitStatus |

The pipeline disables concurrent builds of this job, not every possible independent deployment process. An authenticated push triggers the job and the separate API connection reports status.

## CD release lifecycle

1. Validate the build identifier and calculate the local SHA-256 hash.
2. Connect through SSH using the separately verified host key.
3. Create a unique release directory; reject an existing build number rather than overwrite it.
4. Copy the JAR and verify the hash on staging.
5. Read the previous active release link; choose the candidate via a temporary relative symlink and rename.
6. Restart only the approved application service and validate its state, root route and health endpoint.
7. On failure, attempt to restore the previous link and service; validate recovery and return failure to Jenkins.

Illustrative directory layout (not a disclosure of live filesystem paths):

```text
demo-application/
  current -> releases/build-14
  releases/
    build-11/hello.jar
    build-12/hello.jar
    build-13/hello.jar  # intentionally unhealthy historical test
    build-14/hello.jar  # healthy at recorded closure
```

Keep failed-release evidence and avoid activating the intentionally defective build. Rollback is a runtime recovery action; it does not rewrite GitLab source history.

The Java implementation uses a command-line mode for the CI smoke test and a server mode for staging HTTP checks. It returns expected values from /, /health and /version. The reference application binds to loopback by design.
