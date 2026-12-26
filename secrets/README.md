# Local secrets

This directory is for local-only Docker secrets. Do not commit passwords, private keys, certificates, or other credential values.

Create the files required by srcs/docker-compose.yml locally with strong, unique values. The repository intentionally tracks no secret values.

If a secret has ever been committed or used outside local testing, rotate it before deploying.
