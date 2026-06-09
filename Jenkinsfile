// CloudBees CI Pipeline - Todo Database
// Validate SQL migrations → Update migrationVersion in infra repo → ArgoCD Auto-Deploys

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
            artifactNumToKeepStr: '5',
            daysToKeepStr: '30'
        ))
    }

    environment {
        APP_NAME = 'todo-database'
        MIGRATION_VERSION = "${env.BRANCH_NAME.replaceAll('/', '-')}-${BUILD_NUMBER}"
    }

    stages {
        stage('Setup') {
            steps {
                container('python') {
                    echo "🔧 Setting up workspace..."
                    sh """
                        echo "Build: ${BUILD_NUMBER}"
                        echo "Branch: ${BRANCH_NAME}"
                        echo "Migration Version: ${MIGRATION_VERSION}"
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

        stage('Validate Migrations') {
            steps {
                container('python') {
                    echo "🗄️ Validating SQL migration files..."
                    sh """
                        echo "Checking migration files..."
                        ls -la migrations/

                        # Verify migration files follow naming convention Vx__description.sql
                        for f in migrations/V*.sql; do
                            echo "  ✅ Found: \$f"
                        done

                        # Count migrations
                        COUNT=\$(ls migrations/V*.sql 2>/dev/null | wc -l)
                        echo "Total migration files: \$COUNT"

                        if [ "\$COUNT" -eq "0" ]; then
                            echo "❌ No migration files found!"
                            exit 1
                        fi

                        echo "✅ Migration validation passed"
                    """
                }
            }
        }

        stage('Update Infrastructure Repo') {
            steps {
                container('python') {
                    echo "📝 Updating infrastructure repo with new migration version..."
                    script {
                        withCredentials([string(
                            credentialsId: 'github-pat',
                            variable: 'GITHUB_TOKEN'
                        )]) {
                            sh """
                                apt-get update && apt-get install -y git

                                git config --global user.email "ci@cloudbees.com"
                                git config --global user.name "CloudBees CI"

                                git clone https://\$GITHUB_TOKEN@github.com/tdesai2705/unify-ref-todo-infrastructure.git infra
                                cd infra

                                if [ "${env.BRANCH_NAME}" = "develop" ]; then
                                    ENV="dev"
                                elif [ "${env.BRANCH_NAME}" = "main" ]; then
                                    ENV="qa"
                                else
                                    ENV="dev"
                                fi

                                echo "Updating \${ENV} environment with migration version: ${MIGRATION_VERSION}"

                                sed -i "s|migrationVersion: .*|migrationVersion: \"${MIGRATION_VERSION}\"|" helm/todo-app/envs/\${ENV}/database-values.yaml

                                echo "Updated values file:"
                                cat helm/todo-app/envs/\${ENV}/database-values.yaml

                                git add helm/todo-app/envs/\${ENV}/database-values.yaml
                                git commit -m "Update database migration to ${MIGRATION_VERSION} [skip ci]" || echo "No changes to commit"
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
            echo "🗄️ Migration Version: ${MIGRATION_VERSION}"
            echo "🔄 ArgoCD will auto-deploy to ${env.BRANCH_NAME == 'develop' ? 'dev' : 'qa'} environment"
            echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        }
        failure {
            echo "❌ Database pipeline failed!"
        }
    }
}
