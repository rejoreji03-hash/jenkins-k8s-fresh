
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

        stage('Checkout Source Code') {
            steps {
                checkout scm
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build -t $DOCKER_USER/$IMAGE_NAME:$BUILD_NUMBER .
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKER_USERNAME',
                    passwordVariable: 'DOCKER_TOKEN'
                )]) {
                    sh '''
                        echo "$DOCKER_TOKEN" | docker login \
                            -u "$DOCKER_USERNAME" --password-stdin

                        docker push $DOCKER_USER/$IMAGE_NAME:$BUILD_NUMBER
                    '''
                }
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                sh '''
                    kubectl set image deployment/$DEPLOYMENT_NAME \
                        $CONTAINER_NAME=$DOCKER_USER/$IMAGE_NAME:$BUILD_NUMBER \
                        -n $K8S_NAMESPACE

                    kubectl rollout status deployment/$DEPLOYMENT_NAME \
                        -n $K8S_NAMESPACE --timeout=180s
                '''
            }
        }
    }

    post {
        always {
            sh 'docker logout || true'
        }
    }
}
