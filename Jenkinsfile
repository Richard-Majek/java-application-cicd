// Sanitized reference: example identifiers require authorized configuration.
pipeline {
    agent { label 'linux-agent-example' }
    options {
        timestamps()
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        gitLabConnection('gitlab-demo')
    }
    stages {
        stage('Checkout') {
            steps {
                deleteDir()
                checkout scm
                updateGitlabCommitStatus name: 'jenkins-ci', state: 'running'
            }
        }
        stage('Environment Check') {
            steps { sh 'java -version; javac -version; git --version' }
        }
        stage('Build') {
            steps { sh 'mkdir -p build && javac -d build src/Hello.java' }
        }
        stage('Test') {
            steps {
                sh '''
                    OUTPUT=$(java -cp build Hello)
                    test "$OUTPUT" = "GitLab Jenkins CI/CD successful!"
                '''
            }
        }
        stage('Package') {
            steps {
                sh 'jar --create --file build/hello.jar --main-class Hello -C build Hello.class'
                archiveArtifacts artifacts: 'build/hello.jar', fingerprint: true
            }
        }
        stage('Deploy to Staging') {
            steps {
                sh 'bash -n deploy/staging.sh'
                sshagent(credentials: ['demo-staging-ssh']) {
                    sh 'bash deploy/staging.sh'
                }
            }
        }
    }
    post {
        success { updateGitlabCommitStatus name: 'jenkins-ci', state: 'success' }
        failure { updateGitlabCommitStatus name: 'jenkins-ci', state: 'failed' }
        unstable { updateGitlabCommitStatus name: 'jenkins-ci', state: 'failed' }
        aborted { updateGitlabCommitStatus name: 'jenkins-ci', state: 'canceled' }
    }
}
