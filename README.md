# Laboratorio 3 - Mi despliegue CI/CD en Kubernetes

**Alumno:** Ricardo Aparicio  
**Proyecto:** Aplicación web NestJS con pipeline CI/CD en Kubernetes.

## 1. Descripción

Este laboratorio implementa un flujo CI/CD para construir, probar, publicar y desplegar una aplicación web en un clúster Kubernetes local.

## 2. Tecnologías utilizadas

- Node.js 26 y NestJS.
- pnpm 10.34.10.
- Docker y Docker Hub.
- Kubernetes local (Docker Desktop).
- Jenkins.
- BuildKit rootless.
- Helm.

## 3. Aplicación

La aplicación dispone de dos endpoints:

- `GET /`: devuelve un mensaje de bienvenida.
- `GET /lab`: muestra las variables de entorno `AMBIENTE` y `API_KEY`.

## 4. Construcción de imagen

La imagen se publica en Docker Hub:

`rhaparicio/laboratorio-tres`

La etiqueta utilizada para la publicación manual inicial es:

`ricardo-aparicio`

El pipeline genera etiquetas basadas en el identificador corto del commit.

## 5. Despliegue en Kubernetes

Los recursos se despliegan en el namespace:

`ns-ricardo-aparicio`

Recursos implementados:

- ConfigMap: `config-ricardo-aparicio`
- Secret: `secret-ricardo-aparicio`
- Deployment: `app-ricardo-aparicio`
- Service: `svc-ricardo-aparicio`

El Deployment utiliza dos réplicas.

## 6. Pipeline CI/CD

El archivo `Jenkinsfile` define las siguientes etapas:

1. `install`: instala las dependencias.
2. `test`: ejecuta pruebas unitarias y end-to-end.
3. `build`: compila la aplicación.
4. `push`: construye y publica la imagen en Docker Hub.
5. `deploy`: actualiza el Deployment en Kubernetes.

Jenkins utiliza un agente Kubernetes definido en `agent.yaml`.

## 7. Archivos principales

| Archivo | Descripción |
|---|---|
| `Dockerfile` | Construcción de la imagen |
| `.dockerignore` | Exclusiones del contexto Docker |
| `Jenkinsfile` | Pipeline CI/CD |
| `agent.yaml` | Definición del agente Jenkins |
| `entrega.yaml` | Recursos Kubernetes |
| `jenkins-deployer-rbac.yaml` | Permisos de despliegue |
| `README.md` | Documentación del proyecto |

## 8. Ejecución local

Instalar dependencias:

    pnpm install --frozen-lockfile

Ejecutar pruebas:

    pnpm exec jest --runInBand
    pnpm exec jest --config ./test/jest-e2e.json --runInBand

Compilar:

    pnpm run build

## 9. Verificación en Kubernetes

Consultar los recursos:

    kubectl get pods -n ns-ricardo-aparicio
    kubectl get deployment -n ns-ricardo-aparicio
    kubectl get svc -n ns-ricardo-aparicio

Consultar la aplicación mediante port-forward:

    kubectl port-forward -n ns-ricardo-aparicio svc/svc-ricardo-aparicio 8080:80

En otra terminal:

    curl http://localhost:8080/
    curl http://localhost:8080/lab

## 10. Evidencias

La carpeta `evidencias/` contendrá las capturas y registros que demuestran la ejecución del pipeline y el funcionamiento del despliegue.

## 11. Repositorios

- **GitHub:** https://github.com/apariciorh/laboratorio-tres
- **Docker Hub:** https://hub.docker.com/r/rhaparicio/laboratorio-tres