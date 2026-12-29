# Home Assistant App: GitHub Actions runner

Runs a self-hosted [GitHub Actions runner](https://docs.github.com/en/actions/hosting-your-own-runners) on Home Assistant. Workflows that run here can:

- Start, stop and restart apps through the Supervisor API.
- Read and write the config folders of all apps, under `/app_configs`.
- Reach your home network.

## Before you install

Anyone who can change a workflow in the connected repository controls this access. GitHub [advises against](https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions#hardening-for-self-hosted-runners) self-hosted runners for public repositories, because a pull request from a fork can run code on them.

- Connect only private repositories.
- Turn on two-factor login for every account with write access.

## Install

1. Add the repository `https://github.com/DaanVervacke/ha-apps` under **Settings > Apps > Install app > Repositories**.
2. Install **GitHub Actions runner**.
3. In GitHub, open **Settings > Actions > Runners > New self-hosted runner** in your repository and copy the token from the `config.sh` command.
4. On the **Configuration** tab, set `github_url` and `runner_token`, then start the app.

The log says `Runner registered` and the runner shows as idle in GitHub. You can then clear `runner_token`.

## Options

| Option | What it does |
|--------|--------------|
| `log_level` | How much detail the app writes to its log. |
| `github_url` | URL of the repository or organization, for example `https://github.com/me/my-config`. Changing it after registration has no effect. Reinstall the app to switch. |
| `runner_token` | Registration token from GitHub. Only used when the runner is not registered yet. It expires one hour after you create it. |
| `runner_name` | Name shown under **Settings > Actions > Runners**. Changing it after registration has no effect. |
| `runner_labels` | Extra labels for `runs-on`, comma-separated. GitHub adds `self-hosted`, `linux` and the architecture. Changing them after registration has no effect. |

## Use it in a workflow

Jobs run as root in this app, with the `SUPERVISOR_TOKEN` environment variable set. This job writes a file into the config folder of an app and restarts it:

```yaml
jobs:
  deploy:
    runs-on: [self-hosted, home-assistant]
    steps:
      - uses: actions/checkout@v7
      - run: cp Caddyfile /app_configs/c80c7555_caddy-2/Caddyfile
      - run: >-
          curl -fsS -X POST
          -H "Authorization: Bearer ${SUPERVISOR_TOKEN}"
          http://supervisor/addons/c80c7555_caddy-2/restart
```

The ID of an app is on its page in Home Assistant, in the address bar after `/app/`. All endpoints are in the [Supervisor API reference](https://contributors.home-assistant.io/apps/supervisor-api/).

## Access

This app asks for more access than most apps, because managing other apps is its purpose:

- `hassio_role: manager`, so workflows can start and stop apps. The `default` role can only read. This lowers the security rating by 1.
- `all_app_configs` with write access. Home Assistant has no way to map the config folder of one chosen app.

The AppArmor profile limits writes to `/opt/runner`, `/data`, `/tmp`, `/var/tmp`, `/root`, `/run`, `/dev/shm` and `/app_configs`. Protection mode stays on.

## Limitations

- The runner updates itself while it runs. After a restart of the app, it starts from the version in the image and updates again.
- The runner has no Docker, so container actions and `services:` in workflows do not work.
- To register again, for example with another repository, uninstall and reinstall the app.
- Backups leave out the runner's private key. After a restore, set a new `runner_token` and restart the app to register again.

If a workflow fails with `Permission denied` on a file it should reach, AppArmor blocked it. Run `journalctl _TRANSPORT="audit" -g 'apparmor="DENIED"' | grep github_runner` in **Terminal & SSH** and open an issue with the output.

## Help

Open an issue at [DaanVervacke/ha-apps](https://github.com/DaanVervacke/ha-apps/issues).

## License

MIT. The GitHub Actions runner is licensed under the MIT license by GitHub.
