{
  services.pangolin = {
    enable = true;

    dashboardDomain = "pangolin.snare.dev";
    baseDomain = "snare.dev";

    letsEncryptEmail = "varun@snare.dev";

    dnsProvider = null;

    settings = {
      # TODO: tune
    };
  };
}
