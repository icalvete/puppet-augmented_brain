<p align="center">
  <a href="https://icalvete.github.io/augmented-brain/"><img alt="augmented brain" src="https://icalvete.github.io/augmented-brain/img/logo.svg" width="120"></a>
</p>

# puppet-augmented_brain

What a Linux machine without a desktop needs, as root, to run
[augmented brain](https://github.com/icalvete/augmented-brain) for one user: a keychain,
the GitHub and GitLab CLIs, Tailscale, and services that keep running without a login.

## What augmented brain is

[augmented brain](https://icalvete.github.io/augmented-brain/) gives an AI assistant
(Claude Code) memory, a method and a guard. Your tasks, areas, people and rules are
Markdown files that belong to you, backed up to your own git. The assistant loads them
at the start of every session, so it remembers where you left off. It works through
tasks in phases, and asks before anything risky: a push, root, production, a secret.

On a server it is always on: you work with it from Claude Desktop on your laptop, or
from your phone, and see everything at a glance in its panel.

<p align="center">
  <a href="https://icalvete.github.io/augmented-brain/guide/panel.html"><img alt="The panel of augmented brain: today at a glance" src="https://icalvete.github.io/augmented-brain/img/panel-today.en.webp" width="720"></a>
</p>

<p align="center">
  <a href="https://icalvete.github.io/augmented-brain/guide/how-it-works.html"><img alt="How augmented brain works: your notes, the program and Claude Code" src="https://icalvete.github.io/augmented-brain/img/how-layers.en.svg" width="720"></a>
</p>

- [Website](https://icalvete.github.io/augmented-brain/) ·
  [Documentation](https://icalvete.github.io/augmented-brain/guide/) ·
  [Source](https://github.com/icalvete/augmented-brain)
- **The guide for this module:**
  [On a server managed by Puppet](https://icalvete.github.io/augmented-brain/guide/puppet.html)
  ([en español](https://icalvete.github.io/augmented-brain/guide/puppet.es.html)), with a
  full example of a VPS you work on from your laptop.

## What it does

Besides what needs root, it installs Claude Code and the augmented brain program in the
user's home, once, as that user and with their own installers. Both update themselves
afterwards, so the module pins no version of them; if the machine is rebuilt, they come
back on the next run.

| Parameter | Default | What |
|---|---|---|
| `user` | (required) | The account that runs augmented brain. It must already exist. |
| `keyring` | `true` | `gnome-keyring`, `libsecret-tools` (the `secret-tool` command) and `dbus-user-session`. |
| `gh` | `true` | The GitHub CLI, from GitHub's own apt repository, kept at its latest release. |
| `glab` | `true` | The GitLab CLI, from the `.deb` of one of its releases, checked by sha256 (GitLab has no apt repository, and the distribution's package is far behind). |
| `glab_version` | `1.135.0` | The glab release. |
| `glab_sha256` | the amd64 `.deb` of `1.135.0` | Its sha256, from the release's `checksums.txt`. Change it with `glab_version`; arm64 sets its own. |
| `claude_code` | `true` | Claude Code in `~/.local/bin/claude`, with its own installer, once. Signing in is left to the user. |
| `program` | `true` | The augmented brain program in `~/.local/bin/augmented-brain`, with its installer, once, without setting it up (`AB_NO_INIT=1`): no space is created. |
| `tailscale` | `true` | Tailscale from its own apt repository, with `tailscaled` running. |
| `linger` | `true` | systemd's linger for the user: their services start at boot, without a login. |

It also makes sure `git`, `curl` and `ca-certificates` are there.

## What it leaves to a person

- **Signing in to Claude Code**, and setting up augmented brain: `augmented-brain init`
  for a new space, or a restore from a backup.

- **Joining the tailnet:** `sudo tailscale up`, then turn off key expiry for the machine
  in the Tailscale admin console, or it drops off the tailnet after 180 days.
- **The keychain itself:** creating it, with a password, and unlocking it after each
  reboot. A machine without a desktop has nobody to type that password at boot, so until
  it is unlocked, nothing can read a secret.

## Example

```puppet
node 'dev01.example.com' {
  class { 'augmented_brain':
    user => 'lucia',
  }
}
```

## Requirements

- Ubuntu 26.04 (tested) or another Debian-family release that Tailscale publishes.
- Puppet or OpenVox 6 to 8 (a Puppet 6 server compiling for an OpenVox 8 agent works).
- `puppetlabs/stdlib` (for `ensure_packages`, so it does not clash with other modules
  that install `git` or `curl`).

## License

Apache 2.0.
