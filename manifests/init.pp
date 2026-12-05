# @summary What a Linux machine without a desktop needs, as root, to run augmented brain
#   for one user: a keychain, the GitHub CLI, Tailscale and services that outlive a logout.
#
# Only what needs root. augmented brain and Claude Code are installed by the user, in
# their home, and update themselves: this class does not touch them.
#
# Only core resource types (package, file, exec, service): no dependency on other modules.
# Tested on Ubuntu 26.04 (resolute) with OpenVox 8.
#
# @param user
#   The account that runs augmented brain. It must already exist.
# @param keyring
#   Install the system keychain for a machine without a desktop: gnome-keyring, the
#   secret-tool command (libsecret-tools) and the user's D-Bus session
#   (dbus-user-session). Creating and unlocking the keychain is up to the user.
# @param gh
#   Install the GitHub CLI from the distribution.
# @param glab
#   Install the GitLab CLI from the distribution (often far behind upstream; off by default).
# @param tailscale
#   Install Tailscale from its own apt repository and keep tailscaled running. Joining
#   the tailnet (tailscale up) is left to a person.
# @param linger
#   Turn on systemd's linger for the user, so their services (remote access, timers)
#   start at boot and keep running without a login.
#
# @example
#   class { 'augmented_brain':
#     user => 'lucia',
#   }
class augmented_brain (
  String[1] $user,
  Boolean   $keyring   = true,
  Boolean   $gh        = true,
  Boolean   $glab      = false,
  Boolean   $tailscale = true,
  Boolean   $linger    = true,
) {
  if $facts['os']['family'] != 'Debian' {
    fail("augmented_brain: only Debian and Ubuntu are supported, not ${facts['os']['name']}")
  }

  ensure_packages(['git', 'curl', 'ca-certificates'])

  if $keyring {
    ensure_packages(['gnome-keyring', 'libsecret-tools', 'dbus-user-session'])
  }

  if $gh {
    ensure_packages(['gh'])
  }

  if $glab {
    ensure_packages(['glab'])
  }

  if $tailscale {
    contain augmented_brain::tailscale
  }

  if $linger {
    exec { "augmented_brain-linger-${user}":
      command => "/usr/bin/loginctl enable-linger ${user}",
      creates => "/var/lib/systemd/linger/${user}",
    }
  }
}
