// Assignment 3 - CI/CD pipeline with a containerized Selenium test stage
// Triggered by a GitHub push (webhook). Deploys the app with Docker Compose,
// runs the Selenium tests in a Docker container (headless Chrome) and emails
// the results to the author of the pushed commit. No email address is
// hard-coded: the recipient is read from the commit itself.

pipeline {
    agent any

    triggers {
        githubPush()
    }

    options {
        disableConcurrentBuilds()
        timestamps()
    }

    environment {
        TESTS_REPO   = 'https://github.com/AhmadRahman007/devops-a3-tests.git'
        TEST_IMAGE   = 'a3-selenium-tests:latest'
        APP_NETWORK  = 'a3_default'
        APP_URL      = 'http://a3-web'
    }

    stages {
        stage('Checkout application') {
            steps {
                checkout scm
                script {
                    // Email of the person who made the pushed commit
                    env.COMMIT_AUTHOR_EMAIL = sh(script: "git log -1 --pretty=format:'%ae'", returnStdout: true).trim()
                    env.COMMIT_AUTHOR_NAME  = sh(script: "git log -1 --pretty=format:'%an'", returnStdout: true).trim()
                    env.COMMIT_SHORT        = sh(script: "git rev-parse --short HEAD", returnStdout: true).trim()
                    env.COMMIT_MSG          = sh(script: "git log -1 --pretty=format:'%s'", returnStdout: true).trim()
                    echo "Commit ${env.COMMIT_SHORT} by ${env.COMMIT_AUTHOR_NAME} <${env.COMMIT_AUTHOR_EMAIL}>"
                }
            }
        }

        stage('Build & Deploy (Docker Compose)') {
            steps {
                sh '''
                    docker compose build
                    docker compose up -d --wait
                    docker compose ps
                '''
            }
        }

        stage('Fetch test code') {
            steps {
                dir('selenium-tests') {
                    git url: "${TESTS_REPO}", branch: 'main'
                }
            }
        }

        stage('Test (Selenium in Docker)') {
            steps {
                dir('selenium-tests') {
                    sh 'docker build -t ${TEST_IMAGE} .'
                    sh 'rm -rf reports && mkdir -p reports'
                    // Run the tests inside a container attached to the app's network
                    catchError(buildResult: 'UNSTABLE', stageResult: 'FAILURE') {
                        sh '''
                            docker run --rm \
                              --network ${APP_NETWORK} \
                              --user $(id -u):$(id -g) \
                              -e HOME=/tmp \
                              -e BASE_URL=${APP_URL} \
                              -v "$PWD/reports":/tests/reports \
                              ${TEST_IMAGE}
                        '''
                    }
                }
            }
        }
    }

    post {
        always {
            junit allowEmptyResults: true, testResults: 'selenium-tests/reports/junit.xml'
            archiveArtifacts allowEmptyArchive: true, artifacts: 'selenium-tests/reports/**'
            script {
                // Email-ext tokens, expanded by the plugin when the mail is sent
                def summary = 'Total: ${TEST_COUNTS,var="total"}, Passed: ${TEST_COUNTS,var="pass"}, Failed: ${TEST_COUNTS,var="fail"}, Skipped: ${TEST_COUNTS,var="skip"}'
                emailext(
                    to: env.COMMIT_AUTHOR_EMAIL,
                    subject: "[Jenkins] ${env.JOB_NAME} #${env.BUILD_NUMBER} - ${currentBuild.currentResult}",
                    mimeType: 'text/html',
                    attachmentsPattern: 'selenium-tests/reports/report.html',
                    body: """
                        <h3>Selenium test results</h3>
                        <p>Hi ${env.COMMIT_AUTHOR_NAME},</p>
                        <p>Your push triggered build <b>#${env.BUILD_NUMBER}</b> of <b>${env.JOB_NAME}</b>.</p>
                        <ul>
                          <li>Commit: ${env.COMMIT_SHORT} - ${env.COMMIT_MSG}</li>
                          <li>Build result: <b>${currentBuild.currentResult}</b></li>
                          <li>${summary}</li>
                        </ul>
                        <p>The full HTML test report is attached. Build details: <a href="${env.BUILD_URL}">${env.BUILD_URL}</a></p>
                    """
                )
            }
        }
    }
}
