# @summary What a Linux machine without a desktop needs to run augmented brain for one
#   user: a keychain, the GitHub and GitLab CLIs, Tailscale, services that outlive a
#   logout, and the first install of Claude Code and augmented brain.
#
# Claude Code and augmented brain go in the user's home, installed once as that user;
# they update themselves afterwards, so this class pins no version of them.
#
# Only core resource types (package, file, exec, service), plus ensure_packages and
# ensure_resource from stdlib.
# Tested on Ubuntu 26.04 (resolute) with OpenVox 8.
#
# @param user
#   The account that runs augmented brain. It must already exist.
# @param keyring
#   Install the system keychain for a machine without a desktop: gnome-keyring, the
#   secret-tool command (libsecret-tools) and the user's D-Bus session
#   (dbus-user-session). Creating and unlocking the keychain is up to the user.
# @param gh
#   Install the GitHub CLI from GitHub's own apt repository, kept at its latest release.
# @param glab
#   Install the GitLab CLI from one of its releases (the .deb, checked by sha256).
# @param glab_version
#   The glab release to install. The default is the latest when this module was released.
# @param glab_sha256
#   The sha256 of glab_<version>_linux_<arch>.deb, from the release's checksums.txt. Change
#   it together with glab_version. The default is the amd64 one; arm64 must set its own.
# @param claude_code
#   Install Claude Code in the user's home (~/.local/bin/claude) with its own installer,
#   once. Signing in is left to the user.
# @param program
#   Install the augmented brain program in the user's home (~/.local/bin/augmented-brain)
#   with its installer, once, without setting it up: no space is created.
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
  Boolean   $keyring      = true,
  Boolean   $gh           = true,
  Boolean   $glab         = true,
  String[1] $glab_version = '1.135.0',
  String[1] $glab_sha256  = 'e2eba0ce951b1cdf96b7f7b5a81a6048df38f7ee9b62013c771cfbf9c8302a05',
  Boolean   $claude_code  = true,
  Boolean   $program      = true,
  Boolean   $tailscale    = true,
  Boolean   $linger       = true,
) {
  if $facts['os']['family'] != 'Debian' {
    fail("augmented_brain: only Debian and Ubuntu are supported, not ${facts['os']['name']}")
  }

  ensure_packages(['git', 'curl', 'ca-certificates'])

  if $keyring {
    ensure_packages(['gnome-keyring', 'libsecret-tools', 'dbus-user-session'])
  }

  if $gh {
    contain augmented_brain::gh
  }

  if $glab {
    class { 'augmented_brain::glab':
      version => $glab_version,
      sha256  => $glab_sha256,
    }
    contain augmented_brain::glab
  }

  if $tailscale {
    contain augmented_brain::tailscale
  }

  if $claude_code or $program {
    class { 'augmented_brain::programs':
      user        => $user,
      claude_code => $claude_code,
      program     => $program,
    }
    contain augmented_brain::programs
  }

  if $linger {
    exec { "augmented_brain-linger-${user}":
      command => "/usr/bin/loginctl enable-linger ${user}",
      creates => "/var/lib/systemd/linger/${user}",
    }
  }
}
