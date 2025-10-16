pipeline {
    agent any

    environment {
        DOCKER_USERNAME = "your-dockerhub-username"
        APP_NAME = "myapp"
        DOCKER_CREDENTIALS_ID = "dockerhub-credentials-id"
    }

    stages {
        stage('Clone Repo') {
            steps {
                git 'https://github.com/your-username/your-repo.git' // CHANGE THIS
            }
        }

        stage('Build Docker Image') {
            steps {
                script {
                    def imageName = "${DOCKER_USERNAME}/${APP_NAME}:${env.BUILD_NUMBER}"
                    sh "docker build -t ${imageName} ."
                }
            }
        }

        stage('Push Image to Docker Hub') {
            steps {
                script {
                    def imageName = "${DOCKER_USERNAME}/${APP_NAME}:${env.BUILD_NUMBER}"
                    withCredentials([string(credentialsId: DOCKER_CREDENTIALS_ID, variable: 'DOCKER_PASSWORD')]) {
                        sh "echo ${DOCKER_PASSWORD} | docker login -u ${DOCKER_USERNAME} --password-stdin"
                        sh "docker push ${imageName}"
                    }
                }
            }
        }

        stage('Deploy Green Version') {
            steps {
                script {
                    def imageName = "${DOCKER_USERNAME}/${APP_NAME}:${env.BUILD_NUMBER}"
                    // Update the image of the green deployment
                    sh "kubectl set image deployment/myapp-green myapp=${imageName} --record"
                    // Wait for the rollout to complete
                    sh "kubectl rollout status deployment/myapp-green"
                }
            }
        }

        stage('Confirm Switch to Green') {
            steps {
                input "Switch live traffic to the new Green version?"
                // Patch the service to point to the green deployment's pods
                sh 'kubectl patch service myapp-service -p \'{"spec":{"selector":{"color":"green"}}}\''
            }
        }
    }
}