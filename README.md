# Daan Vervacke's apps

Home Assistant apps.

[![Open your Home Assistant instance and show the add app repository dialog with a specific repository URL pre-filled.](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FDaanVervacke%2Fha-apps)

## Apps

### [GitHub Actions runner](./github_runner)

![Supports aarch64 Architecture][aarch64-shield]
![Supports amd64 Architecture][amd64-shield]

Self-hosted GitHub Actions runner that can manage apps and their config folders.

## Releasing

1. Change the app, raise `version` in its `config.yaml` and add an entry to its `CHANGELOG.md`.
2. Push to `main`. The **Builder** workflow builds and publishes the images for that version.

To rebuild every app without a change, run **Builder** from the **Actions** tab on `main`.

The first time an image is published, make it public under **Packages** on GitHub.

[aarch64-shield]: https://img.shields.io/badge/aarch64-yes-green.svg
[amd64-shield]: https://img.shields.io/badge/amd64-yes-green.svg
