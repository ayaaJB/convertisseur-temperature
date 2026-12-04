pipeline {
    agent any

    environment {
        IMAGE     = "MON_ID_DOCKERHUB/convertisseur-temperature"
        CONTAINER = "test-convertisseur-${BUILD_NUMBER}"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                sh 'git log -1 --oneline'
            }
        }

        stage('Installation') {
            steps {
                sh '''
                    python3 -m venv venv
                    . venv/bin/activate
                    pip install -r requirements.txt
                '''
            }
        }

        stage('Tests unitaires') {
            steps {
                sh '''
                    . venv/bin/activate
                    mkdir -p rapports
                    pytest -v --junitxml=rapports/junit.xml
                '''
            }
            post {
                always { junit 'rapports/junit.xml' }
            }
        }

        stage('Build image') {
            steps {
                sh 'docker build -t $IMAGE:$BUILD_NUMBER -t $IMAGE:latest .'
            }
        }

        stage('Test de l image') {
            steps {
                sh '''
                    docker run -d --name $CONTAINER $IMAGE:$BUILD_NUMBER
                    for i in 1 2 3 4 5 6 7 8 9 10; do
                        if docker exec $CONTAINER python -c "import urllib.request; urllib.request.urlopen('http://localhost:8501/_stcore/health')"; then
                            echo "Application OK"
                            exit 0
                        fi
                        sleep 3
                    done
                    echo "L application ne repond pas"
                    exit 1
                '''
            }
            post {
                always { sh 'docker rm -f $CONTAINER || true' }
            }
        }

        stage('Push Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub',
                                                  usernameVariable: 'DH_USER',
                                                  passwordVariable: 'DH_TOKEN')]) {
                    sh '''
                        echo "$DH_TOKEN" | docker login -u "$DH_USER" --password-stdin
                        docker push $IMAGE:$BUILD_NUMBER
                        docker push $IMAGE:latest
                    '''
                }
            }
        }
    }

    post {
        always { sh 'docker logout || true' }
    }
}