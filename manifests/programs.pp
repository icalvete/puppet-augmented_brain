# @summary Claude Code and the augmented brain program, installed once in the user's home
#   with their own installers, run as that user.
#
# Only the first install: both update themselves afterwards, so Puppet pins no version
# and never fights an update. If the machine is rebuilt, they come back on the next run.
# augmented brain is installed without setting up (AB_NO_INIT=1): no space, no settings.
# A space is created with `augmented-brain init`, or comes back from a backup.
# Signing in to Claude Code is left to the user.
#
# @api private
class augmented_brain::programs (
  String[1] $user,
  Boolean   $claude_code,
  Boolean   $program,
) {
  assert_private()

  $home = "/home/${user}"
  $env  = ["HOME=${home}", "USER=${user}", "LOGNAME=${user}", 'SHELL=/bin/bash']

  Exec {
    user        => $user,
    cwd         => $home,
    environment => $env,
    provider    => 'shell',
    path        => ["${home}/.local/bin", '/usr/local/bin', '/usr/bin', '/bin'],
    timeout     => 900,
    require     => Package['curl', 'ca-certificates', 'git'],
  }

  if $claude_code {
    exec { "augmented_brain-claude-code-${user}":
      command => 'set -o pipefail; curl -fsSL https://claude.ai/install.sh | bash',
      creates => "${home}/.local/bin/claude",
    }
  }

  if $program {
    exec { "augmented_brain-program-${user}":
      command => 'set -o pipefail; curl -fsSL https://github.com/icalvete/augmented-brain/releases/latest/download/install.sh | AB_NO_INIT=1 AB_NO_DESKTOP=1 AB_NO_GH=1 sh',
      creates => "${home}/.local/bin/augmented-brain",
    }
  }
}
