_: {
  den.aspects.darkness.nixos = {
    nix = {
      daemonCPUSchedPolicy = "idle";
      daemonIOSchedClass = "idle";
      # A build this long is a compile that belongs in a binary cache, so the deploy fails instead.
      settings.timeout = 600;
    };

    systemd.services.comin.serviceConfig = {
      CPUSchedulingPolicy = "idle";
      IOSchedulingClass = "idle";
    };
  };
}
