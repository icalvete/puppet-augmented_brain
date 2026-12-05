# @summary Tailscale from its own apt repository, with tailscaled running.
#
# The repository's key and list are the ones Tailscale publishes for each release of the
# distribution (https://pkgs.tailscale.com/stable/). Joining the tailnet is left to a
# person: `sudo tailscale up`, then turn off key expiry for the machine in the admin
# console, or it drops off the tailnet after 180 days.
#
# @api private
class augmented_brain::tailscale {
  assert_private()

  $distro   = downcase($facts['os']['name'])
  $codename = $facts['os']['distro']['codename']
  $base     = "https://pkgs.tailscale.com/stable/${distro}/${codename}"
  $keyring  = '/usr/share/keyrings/tailscale-archive-keyring.gpg'
  $list     = '/etc/apt/sources.list.d/tailscale.list'

  exec { 'augmented_brain-tailscale-key':
    command => "/usr/bin/curl -fsSL -o ${keyring} ${base}.noarmor.gpg",
    creates => $keyring,
    require => Package['curl', 'ca-certificates'],
  }

  exec { 'augmented_brain-tailscale-list':
    command => "/usr/bin/curl -fsSL -o ${list} ${base}.tailscale-keyring.list",
    creates => $list,
    require => Exec['augmented_brain-tailscale-key'],
    notify  => Exec['augmented_brain-tailscale-apt-update'],
  }

  exec { 'augmented_brain-tailscale-apt-update':
    command     => '/usr/bin/apt-get update',
    refreshonly => true,
  }

  package { 'tailscale':
    ensure  => installed,
    require => Exec['augmented_brain-tailscale-apt-update'],
  }

  service { 'tailscaled':
    ensure  => running,
    enable  => true,
    require => Package['tailscale'],
  }
}
