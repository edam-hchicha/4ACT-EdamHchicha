pipeline {
    agent any

    environment {
        MAVEN_OPTS = "-Xmx512m -Xms256m"
        DOCKER_IMAGE = "edamhchicha/edamhchicha-4act-appgestiondesprojets"
        DOCKER_CREDS = "dockerhub-creds"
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
                    sh 'mvn clean compile -DskipTests=true'
                }
            }
        }

        stage('SonarQube Analysis') {
            steps {
                dir('backend') {
                    withSonarQubeEnv('SonarQube') {
                        sh 'mvn org.sonarsource.scanner.maven:sonar-maven-plugin:sonar -Dsonar.projectKey=4ACT-EdamHchicha -Dsonar.projectName=4ACT-EdamHchicha'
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
        post {
        success {
            mail to: 'edamhchicha301@gmail.com',
                 subject: "Jenkins BUILD SUCCESS: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                 body: "Le pipeline ${env.JOB_NAME} (#${env.BUILD_NUMBER}) a réussi avec succès !\nDétails : ${env.BUILD_URL}"
        }
        failure {
            mail to: 'edamhchicha301@gmail.com',
                 subject: "Jenkins BUILD FAILURE: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                 body: "Le pipeline ${env.JOB_NAME} (#${env.BUILD_NUMBER}) a échoué.\nLogs : ${env.BUILD_URL}"
        }
    }
    }
}
