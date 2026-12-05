# @summary The GitHub CLI from GitHub's own apt repository, kept at its latest release.
#
# The key and the source line are the ones in GitHub's install instructions
# (https://github.com/cli/cli/blob/trunk/docs/install_linux.md). The key file holds the
# current signing key and the previous one, already expired: apt uses the current one.
#
# @api private
class augmented_brain::gh {
  assert_private()

  $keyring = '/etc/apt/keyrings/githubcli-archive-keyring.gpg'
  $list    = '/etc/apt/sources.list.d/github-cli.list'
  $arch    = $facts['os']['architecture']

  ensure_resource('file', '/etc/apt/keyrings', {
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  })

  exec { 'augmented_brain-gh-key':
    command => "/usr/bin/curl -fsSL -o ${keyring} https://cli.github.com/packages/githubcli-archive-keyring.gpg && /usr/bin/chmod 0644 ${keyring}",
    creates => $keyring,
    require => [File['/etc/apt/keyrings'], Package['curl', 'ca-certificates']],
  }

  file { $list:
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => "# Puppet (augmented_brain::gh)\ndeb [arch=${arch} signed-by=${keyring}] https://cli.github.com/packages stable main\n",
    require => Exec['augmented_brain-gh-key'],
    notify  => Exec['augmented_brain-gh-apt-update'],
  }

  exec { 'augmented_brain-gh-apt-update':
    command     => '/usr/bin/apt-get update',
    refreshonly => true,
  }

  # latest: the first run after a new release upgrades it; otherwise nothing changes.
  package { 'gh':
    ensure  => latest,
    require => Exec['augmented_brain-gh-apt-update'],
  }
}
