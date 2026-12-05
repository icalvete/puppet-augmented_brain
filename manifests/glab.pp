# @summary The GitLab CLI from one of its own releases: the .deb of a fixed version,
#   checked against its sha256 before dpkg sees it.
#
# GitLab publishes no apt repository for glab, and the distribution's package is far
# behind, so the release is pinned here. To move to a new one, change both parameters:
# the sha256 is in the release's checksums.txt.
#
# @api private
class augmented_brain::glab (
  Pattern[/\A\d+\.\d+\.\d+\z/] $version,
  Pattern[/\A[0-9a-f]{64}\z/]  $sha256,
) {
  assert_private()

  $arch = $facts['os']['architecture'] ? {
    /^(amd64|x86_64)$/  => 'amd64',
    /^(arm64|aarch64)$/ => 'arm64',
    default             => fail("augmented_brain: no glab release for ${facts['os']['architecture']}"),
  }
  $deb  = "glab_${version}_linux_${arch}.deb"
  $url  = "https://gitlab.com/gitlab-org/cli/-/releases/v${version}/downloads/${deb}"
  $dir  = '/var/cache/augmented_brain'
  $path = "${dir}/${deb}"

  file { $dir:
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  # Downloaded under a temporary name and moved into place only if the sha256 matches:
  # a bad download never reaches dpkg, and the next run tries again.
  exec { "augmented_brain-glab-${version}":
    command  => "curl -fsSL -o '${path}.part' '${url}' && echo '${sha256}  ${path}.part' | sha256sum -c --quiet - && mv '${path}.part' '${path}' || { rm -f '${path}.part'; exit 1; }",
    provider => 'shell',
    path     => ['/usr/bin', '/bin'],
    creates  => $path,
    require  => [File[$dir], Package['curl', 'ca-certificates']],
  }

  package { 'glab':
    ensure   => latest,
    provider => 'dpkg',
    source   => $path,
    require  => Exec["augmented_brain-glab-${version}"],
  }
}
