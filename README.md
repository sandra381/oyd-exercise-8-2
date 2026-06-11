# Exercise 8.2 — OIDC Federation + Secrets Manager
## Descripción

Este ejercicio reemplaza la autenticación tradicional de AWS usando llaves de acceso almacenadas en GitHub Secrets, por autenticación sin llaves (keyless auth) mediante OIDC Federation. Además, almacena credenciales sensibles de la aplicación en AWS Secrets Manager en vez de variables de entorno.

### ¿Qué es OIDC?
OIDC (OpenID Connect) es un protocolo de identidad. En este caso, GitHub Actions genera un token de corta duración que prueba su identidad ante AWS. AWS verifica que el token viene exactamente del repositorio y rama correctos, y si es así, otorga acceso temporal. Nunca se guardan llaves permanentes en ningún lado.

## Estructura

```
oyd-exercise-8-2/
├── main.tf            # OIDC provider, CI runner role, Secrets Manager
├── variables.tf       # Variables del proyecto
├── outputs.tf         # ARN del rol y del secreto
├── dev.tfvars         # Valores para el ambiente dev
├── .github/
│   └── workflows/
│       └── ci.yml     # Workflow de GitHub Actions con autenticación OIDC
└── evidence/
    └── ci-run.png     # Screenshot del CI corriendo exitosamente
```

## Recursos creados

| Recurso | Descripción |
|---|---|
| `aws_iam_openid_connect_provider` | Registra a GitHub Actions como proveedor de identidad confiable en AWS |
| `aws_iam_role.ci_runner` | Rol que asume GitHub Actions al correr el CI |
| `aws_iam_role_policy.ci_runner` | Permisos mínimos para que el CI pueda autenticarse y validar |
| `aws_secretsmanager_secret` | Almacén seguro para la contraseña de la base de datos |
| `aws_secretsmanager_secret_version` | Valor inicial del secreto con protección contra sobreescritura |

## Explicación por Task

**Task 1 — OIDC Provider**  
Se registra `https://token.actions.githubusercontent.com` como proveedor de identidad en AWS. El `thumbprint` es la huella digital del certificado de GitHub para que AWS pueda verificarlo.

**Task 2 — CI Runner Role**  
Se crea un rol IAM que solo puede ser asumido por tokens que vengan exactamente del repo `sandra381/oyd-exercise-8-2` en la rama `main`. Se usa `StringEquals` (no `StringLike`) para evitar comodines que permitirían acceso desde otros repositorios.

**Task 3 — Secrets Manager**  
La contraseña de la base de datos se guarda en Secrets Manager en vez de una variable de entorno. El bloque `lifecycle ignore_changes` protege el valor para que rotaciones manuales futuras no sean sobreescritas por Terraform.

**Task 4 — CI Workflow**  
El archivo `ci.yml` fue actualizado para usar `role-to-assume` en vez de llaves de acceso. El permiso `id-token: write` le permite al workflow solicitar el token OIDC de GitHub.

## Cómo ejecutar

```bash
terraform init
terraform validate
terraform apply -var-file=dev.tfvars -auto-approve
```

## Outputs

- `ci_runner_role_arn` — ARN del rol que usa GitHub Actions
- `db_password_secret_arn` — ARN del secreto en Secrets Manager

## Evidencia

Screenshot del CI corriendo exitosamente con autenticación OIDC:

![CI Run](evidence/ci-run.png)

[Ver workflow en GitHub Actions](https://github.com/sandra381/oyd-exercise-8-2/actions)