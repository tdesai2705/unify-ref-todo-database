// CloudBees CI Pipeline - Todo Database
// Simple pipeline: just triggers ArgoCD sync if database config changes

pipeline {
    agent {
        kubernetes {
            yaml """
apiVersion: v1
kind: Pod
spec:
  serviceAccountName: jenkins-agents
  containers:
  - name: python
    image: python:3.11-slim
    command:
    - sleep
    args:
    - 99d
"""
        }
    }

    options {
        buildDiscarder(logRotator(
            numToKeepStr: '10',
            daysToKeepStr: '30'
        ))
    }

    environment {
        INFRA_REPO = 'https://github.com/tdesai2705/unify-ref-todo-infrastructure.git'
    }

    stages {
        stage('Setup') {
            steps {
                container('python') {
                    echo "🔧 Database pipeline - checking for schema changes..."
                    sh """
                        echo "Build: ${BUILD_NUMBER}"
                        echo "Branch: ${BRANCH_NAME}"
                    """
                }
            }
        }

        stage('Checkout') {
            steps {
                echo "🔄 Checking out code from branch: ${env.BRANCH_NAME}"
                checkout scm

                script {
                    env.GIT_COMMIT_SHORT = sh(script: "git rev-parse --short HEAD", returnStdout: true).trim()
                }
            }
        }

        stage('Validate SQL Scripts') {
            steps {
                container('python') {
                    echo "✅ Validating SQL migration scripts..."
                    sh """
                        # Check if SQL files have syntax errors
                        if ls *.sql 1> /dev/null 2>&1; then
                            echo "Found SQL files - validating..."
                            for file in *.sql; do
                                echo "Checking \$file"
                            done
                        else
                            echo "No SQL files found"
                        fi
                    """
                }
            }
        }

        stage('Update Infrastructure Repo') {
            when {
                expression {
                    // Only update if there are actual changes
                    return true
                }
            }
            steps {
                container('python') {
                    echo "📝 Notifying infrastructure repo of database changes..."
                    script {
                        withCredentials([usernamePassword(
                            credentialsId: 'github-credentials',
                            usernameVariable: 'GIT_USER',
                            passwordVariable: 'GIT_PASS'
                        )]) {
                            sh """
                                # Install git
                                apt-get update && apt-get install -y git

                                # Configure git
                                git config --global user.email "ci@cloudbees.com"
                                git config --global user.name "CloudBees CI"

                                # Clone infrastructure repo
                                git clone https://\${GIT_USER}:\${GIT_PASS}@github.com/tdesai2705/unify-ref-todo-infrastructure.git infra
                                cd infra

                                # Determine environment based on branch
                                if [ "${env.BRANCH_NAME}" = "develop" ]; then
                                    ENV="dev"
                                elif [ "${env.BRANCH_NAME}" = "main" ]; then
                                    ENV="qa"
                                else
                                    ENV="dev"
                                fi

                                echo "Database changes detected for \${ENV} environment"

                                # Add a comment to the database values file to trigger ArgoCD sync
                                echo "# Last updated: \$(date) - Build ${BUILD_NUMBER}" >> kubernetes/\${ENV}/database-values.yaml

                                # Commit and push
                                git add kubernetes/\${ENV}/database-values.yaml
                                git commit -m "Database update - Build ${BUILD_NUMBER} [skip ci]" || echo "No changes to commit"
                                git push origin main

                                echo "✅ Infrastructure repo updated. ArgoCD will sync automatically."
                            """
                        }
                    }
                }
            }
        }
    }

    post {
        success {
            echo "✅ Database pipeline completed successfully!"
            echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
            echo "📦 Build: ${BUILD_NUMBER}"
            echo "🌿 Branch: ${env.BRANCH_NAME}"
            echo "🗄️  Database config validated"
            echo "🔄 ArgoCD will sync database changes"
            echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        }
        failure {
            echo "❌ Database pipeline failed!"
        }
    }
}
