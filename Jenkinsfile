
pipeline {
    agent any

    environment {
        DOCKER_USER = 'rejoreji'
        IMAGE_NAME = 'fresh-k8s-app'
        K8S_NAMESPACE = 'jenkins-fresh'
        DEPLOYMENT_NAME = 'fresh-app-deployment'
        CONTAINER_NAME = 'fresh-nginx'
    }

    stages {

        stage('Build Docker Image') {
            steps {
                echo 'Building Docker image...'

                bat '''
                    docker build -t %DOCKER_USER%/%IMAGE_NAME%:%BUILD_NUMBER% .
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                echo 'Logging in and pushing image to Docker Hub...'

                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKER_USERNAME',
                    passwordVariable: 'DOCKER_TOKEN'
                )]) {
                    bat '''
                        powershell -NoProfile -NonInteractive -Command "$env:DOCKER_TOKEN | docker login -u $env:DOCKER_USERNAME --password-stdin; exit $LASTEXITCODE"

                        if errorlevel 1 exit /b 1

                        docker push %DOCKER_USER%/%IMAGE_NAME%:%BUILD_NUMBER%
                    '''
                }
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                echo 'Deploying application to Kubernetes...'

                bat '''
                    kubectl set image deployment/%DEPLOYMENT_NAME% %CONTAINER_NAME%=%DOCKER_USER%/%IMAGE_NAME%:%BUILD_NUMBER% -n %K8S_NAMESPACE%

                    if errorlevel 1 exit /b 1

                    kubectl rollout status deployment/%DEPLOYMENT_NAME% -n %K8S_NAMESPACE% --timeout=180s
                '''
            }
        }
    }

    post {
        always {
            echo 'Cleaning up Docker login...'
            bat 'docker logout'
        }

        success {
            echo 'CI/CD Pipeline completed successfully!'
        }

        failure {
            echo 'CI/CD Pipeline failed. Check the console output.'
        }
    }
}
