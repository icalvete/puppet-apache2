class apache2::install {

  package {$apache2::params::package:
    ensure => present
  }

  case $facts['os']['distro']['codename'] {
    /^(bionic|focal|jammy|noble)/: {
      file {'get_libapache2-mod-fastcgi':
        ensure => present,
        path   => '/tmp/libapache2-mod-fastcgi_2.4.deb',
        source => "puppet:///modules/${module_name}/libapache2-mod-fastcgi_2.4.deb",
      }
      exec {'install_libapache2-mod-fastcgi':
        command  => '/usr/bin/dpkg -i /tmp/libapache2-mod-fastcgi_2.4.deb; /usr/bin/apt-get -f install',
        provider => 'shell',
        unless   => '/usr/bin/dpkg -l "libapache2-mod-fastcgi" | /bin/grep -q ^ii',
        require  => File['get_libapache2-mod-fastcgi']
      }

      # El .deb de mod-wsgi es para python2 (Depends python2, libpython2.7):
      # en jammy y noble dpkg -i falla siempre y no queda instalado. Solo se
      # intenta donde puede instalarse.
      if $facts['os']['distro']['codename'] =~ /^(bionic|focal)/ {
        file {'get_libapache2-mod-wsgi':
          ensure => present,
          path   => '/tmp/libapache2-mod-wsgi.deb',
          source => "puppet:///modules/${module_name}/libapache2-mod-wsgi.deb",
        }
        exec {'install_libapache2-mod-wsgi':
          command  => '/usr/bin/dpkg -i /tmp/libapache2-mod-wsgi.deb; /usr/bin/apt-get -f install',
          provider => 'shell',
          unless   => '/usr/bin/dpkg -l "libapache2-mod-wsgi" | /bin/grep -q ^ii',
          require  => File['get_libapache2-mod-wsgi']
        }
      }
    }
    default: {
      package {'libapache2-mod-fastcgi':
        ensure => present
      }

      package {'libapache2-mod-wsgi':
        ensure => present
      }
    }
  }
}
