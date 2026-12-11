{lib, ...}: {
  networking = {
    # Use networkmanager for connecting to networks by default.
    networkmanager = {
      enable = true;
      # Let systemd-resolved do EVERYTHING.
      dns = lib.mkForce "systemd-resolved";
    };

    # Oftentimes, predictable network interface names can be
    # more confusing to type out and debug on normal systems.
    # For systems where this property is desired, configure
    # stable names using hints like physical MAC addresses
    # instead of relying on the default Linux stable naming,
    # and with `systemd-networkd` rather than default facilities.
    usePredictableInterfaceNames = lib.mkDefault false;

    # DHCP can be handled by `systemd-resolved`. This also prevents
    # conflicts with other dynamically configured nameservers, such
    # as Pangolin or Tailscale.
    useDHCP = false;
    dhcpcd.enable = false;

    # Use Quad9 for default DNS nameservers
    nameservers = [
      "9.9.9.9"
      "9.9.9.10"
      "9.9.9.11"
      "2620:fe::9"
      "2620:fe::10"
      "2620:fe::11"
    ];

    # Again, we use `systemd-resolved` instead by default.
    resolvconf = {
      enable = false;
      useLocalResolver = false;
    };
  };

  # `systemd-resolved`, my beloved. I hope you can serve as the best
  # collector of DNS configuration so that I do not have to worry about
  # you anymore.
  #
  # Captive portals should be fired into the fucking sun.
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSSEC = "allow-downgrade";
      DNSOverTLS = "opportunistic";

      # Avahi handles mDNS for us instead since it is more feature-complete.
      MulticastDNS = "no";
    };
  };

  # Avahi provides mDNS resolution for local networks.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    settings = {
      publish = {
        disable-publishing = false;
        disable-user-service-publishing = false;

        publish-addresses = true;
        publish-domain = true;
        publish-workstation = true;
        publish-hinfo = true;
      };
    };
  };
}
