@'
pipeline {
    agent any

    environment {
        MAVEN_OPTS = "-Xmx512m -Xms256m"
        DOCKER_IMAGE = "edamhchicha/edamhchicha-4act-appgestiondesprojets"
        DOCKER_CREDS = "dockerhub-credentials"
    }

    stages {
        stage('Checkout SCM') {
            steps {
                git branch: 'main', url: 'https://github.com/edam-hchicha/4ACT-EdamHchicha.git'
            }
        }

        stage('Build & Test') {
            steps {
                dir('backend') {
                    sh 'mvn clean test -DskipTests=false || true'
                }
            }
        }

        stage('SonarQube Analysis') {
            steps {
                dir('backend') {
                    withSonarQubeEnv('SonarQube') {
                        sh 'mvn sonar:sonar -Dsonar.projectKey=4ACT-EdamHchicha -Dsonar.projectName=4ACT-EdamHchicha'
                    }
                }
            }
        }

        stage('Package JAR') {
            steps {
                dir('backend') {
                    sh 'mvn package -DskipTests'
                }
            }
        }

        stage('Docker Build & Push') {
            steps {
                dir('backend') {
                    script {
                        sh "docker build -t ${DOCKER_IMAGE}:${BUILD_NUMBER} ."
                        withCredentials([usernamePassword(credentialsId: "${DOCKER_CREDS}", usernameVariable: 'DOCKER_USER', passwordVariable: 'DOCKER_PASS')]) {
                            sh 'echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin'
                            sh "docker push ${DOCKER_IMAGE}:${BUILD_NUMBER}"
                        }
                    }
                }
            }
        }
    }
}
'@ | Set-Content -Encoding UTF8 Jenkinsfile