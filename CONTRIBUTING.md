# ✨ Contributing to QGIS-Certficiation-Website

Thank you for your interest in contributing to the QGIS Certficiation Website! We welcome all types of contributions, including bug reports, feature suggestions, code improvements, and documentation updates. Please review the guidelines below to help ensure a smooth and effective contribution process.

![-----------------------------------------------------](./img/green-gradient.png)

## 🧑💻 Development Setup

To get started with development, you can run the application in debug mode using Docker Compose. Several helpful Docker Compose commands are already defined in the `deployment/Makefile`.

## 🏃 Prerequisites

This project requires [Docker](https://www.docker.com/) and [Docker Compose](https://docs.docker.com/compose/) for both development and production environments. Please make sure both are installed on your system before proceeding.

![Docker logo](https://www.docker.com/wp-content/uploads/2022/03/Moby-logo.png)

Verify your installation with:
```bash
docker --version
docker-compose --version
```

![-----------------------------------------------------](./img/green-gradient.png)

## 🛒 Cloning the Repository

- Clone the repository:
  ```sh
  git clone https://github.com/qgis/QGIS-Certficiation-Website.git
  ```
- Check your current directory:
  ```sh
  pwd
  ```
- The repository path should be `<your current directory>/QGIS-Certficiation-Website`
- Navigate to the project directory:
  ```sh
  cd QGIS-Certficiation-Website/
  ```

![-----------------------------------------------------](./img/green-gradient.png)

## Pre-commit Hooks

This repository uses [pre-commit](https://pre-commit.com/) to automate code quality checks before each commit. To set it up:

1. Install pre-commit (if not already installed):
    ```sh
    pip install pre-commit
    ```

2. Install the hooks defined in `.pre-commit-config.yaml`:
    ```sh
    pre-commit install
    ```

Now, the configured checks (such as linting and formatting) will run automatically when you commit changes.

![-----------------------------------------------------](./img/green-gradient.png)

### ❄️ Nix

If you use Nix or NixOS, you can set up the development environment with:

```sh
nix-shell
./vscode.sh
```
*Note: The Nix shell will soon install all dependencies automatically.*

![-----------------------------------------------------](./img/green-gradient.png)

### ⚡️ Quick Start

- Generate your `.env` file from the example and update it with your email configuration:
  ```sh
  cd deployment
  cp .env.example .env
  nano .env  # Edit as needed
  ```

- Build and start the application:
  ```sh
  make build
  make devweb
  ```

- Run migrations and load initial data:
  ```sh
  make shell c=devweb
  python manage.py migrate
  python manage.py loaddata certification/fixtures/initial_data.json
  # Exit the shell with Ctrl+D
  ```

- Start the development server:
  ```sh
  make devweb-runserver
  ```

Open your browser and visit [http://localhost:62202](http://localhost:62202). The default super admin credentials are `qgisadmin` / `qgisadmin`.

![-----------------------------------------------------](./img/green-gradient.png)

### ⚙️ Where each setting comes from

The production settings read these variables from the environment. If you leave them unset, the Docker stack works as it did before.

| Variable | Default | What it does |
|---|---|---|
| `DEBUG` | `False` | Accepts `true`, `1` or `yes` in any case. Keep it off on any public server. |
| `DOMAIN_NAME` | unset | Public hostnames, comma separated. It fills `ALLOWED_HOSTS` and `CSRF_TRUSTED_ORIGINS`, and `VALID_DOMAIN` when that list is empty. Unset, the site accepts any host and trusts `https://*.qgis.org`. |
| `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT` | `qgis_certification`, `qgis_certification`, empty, `/var/run/postgresql`, `5432` | The database connection. The `DATABASE_*` names in `deployment/.env` still work. |
| `MEDIA_ROOT` | `/home/web/media` | Where uploads are kept. |
| `STATIC_ROOT` | `/home/web/static` | Where `collectstatic` writes. |
| `GDAL_LIBRARY_PATH`, `GEOS_LIBRARY_PATH` | unset | Explicit library paths. Leave them unset unless Django cannot find the libraries. |
| `DJANGO_LOCAL_SETTINGS` | `settings_local.py` | The local settings file. A bare name sits next to the settings modules, and an absolute path points anywhere else. |

Every secret goes in `django_project/core/settings/settings_local.py`. The file is git-ignored, and its name must end in `.py`. We create it with a random `SECRET_KEY` the first time the site starts, so its folder must be writable. To set your own key, generate one with `openssl rand -base64 48`.

`settings_local.py.templ` lists every setting the file can hold. Copy only the lines you fill in, because the settings apply the file last and it wins over the environment.

We no longer read `secret.py`. If your server still has one, copy its `SECRET_KEY` into `settings_local.py` before you deploy. Otherwise everyone gets logged out.

![-----------------------------------------------------](./img/green-gradient.png)

### More Information

For detailed instructions, please refer to the [README-dev](./README-dev.md) and [README-docker](./README-docker.md) files. These documents provide comprehensive information about both development and production environments, similar to the original [Projecta](https://github.com/kartoza/projecta.git) application.

![-----------------------------------------------------](./img/green-gradient.png)
