pipeline {
    agent {
        kubernetes {
            yamlFile 'agent.yaml'
            defaultContainer 'node'
            retries 2
        }
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
    }

    environment {
        IMAGE_REPO = 'rhaparicio/laboratorio-tres'
        APP_NAMESPACE = 'ns-ricardo-aparicio'
        APP_DEPLOYMENT = 'app-ricardo-aparicio'
        APP_CONTAINER = 'app-ricardo-aparicio'
    }

    stages {

        stage('install') {
            steps {
                container('node') {
                    sh '''
                        set -eu
                        npm install --prefix /tmp/pnpm pnpm@10.34.10
                        export PATH="/tmp/pnpm/node_modules/.bin:$PATH"

                        node --version
                        pnpm --version
                        pnpm install --frozen-lockfile
                    '''
                }
            }
        }

        stage('test') {
            steps {
                container('node') {
                    sh '''
                        set -eu
                        export PATH="/tmp/pnpm/node_modules/.bin:$PATH"

                        echo "Pruebas unitarias"
                        pnpm exec jest --runInBand

                        echo "Pruebas E2E"
                        pnpm exec jest --config ./test/jest-e2e.json --runInBand
                    '''
                }
            }
        }

        stage('build') {
            steps {
                container('node') {
                    sh '''
                        set -eu
                        export PATH="/tmp/pnpm/node_modules/.bin:$PATH"

                        pnpm run build
                        test -f dist/main.js
                    '''
                }
            }
        }

        stage('push') {
            steps {
                script {
                    if (!env.GIT_COMMIT) {
                        error('Jenkins no proporcionó GIT_COMMIT después del checkout SCM.')
                    }
                    env.IMAGE_TAG = env.GIT_COMMIT.take(7)

                    echo "Construyendo y publicando ${env.IMAGE_REPO}:${env.IMAGE_TAG}"
                }

                container('buildkit') {
                    sh '''
                        set -eu

                        buildctl-daemonless.sh build \
                          --frontend dockerfile.v0 \
                          --local context=. \
                          --local dockerfile=. \
                          --output "type=image,name=docker.io/${IMAGE_REPO}:${IMAGE_TAG},push=true"
                    '''
                }
            }
        }

        stage('deploy') {
            steps {
                container('kubectl') {
                    withKubeConfig(credentialsId: 'kubeconfig-ricardo') {
                        sh '''
                            set -eu

                            IMAGE="docker.io/${IMAGE_REPO}:${IMAGE_TAG}"

                            kubectl -n "$APP_NAMESPACE" set image \
                              deployment/"$APP_DEPLOYMENT" \
                              "$APP_CONTAINER"="$IMAGE"

                            kubectl -n "$APP_NAMESPACE" rollout status \
                              deployment/"$APP_DEPLOYMENT" \
                              --timeout=180s

                            kubectl -n "$APP_NAMESPACE" get deployment "$APP_DEPLOYMENT"
                        '''
                    }
                }
            }
        }
    }

    post {
        success {
            echo 'Laboratorio 3: pipeline completado correctamente.'
        }

        failure {
            echo 'Laboratorio 3: revisar los logs del pipeline.'
        }

        always {
            deleteDir()
        }
    }
}
