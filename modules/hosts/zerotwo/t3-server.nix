{ inputs, ... }:
{
  den.aspects.zerotwo.provides.t3-server = {
    user.linger = true;

    homeManager =
      { lib, pkgs, ... }:
      let
        t3code = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.t3code;
      in
      {
        home.packages = [ t3code ];

        systemd.user.services.t3code = {
          Unit.Description = "T3 Code server";
          Service = {
            # t3 probes Tailscale once at start and leaves Serve off when it is not up yet.
            ExecStartPre = "${lib.getExe pkgs.tailscale} wait";
            ExecStart = "${lib.getExe pkgs.bash} --login -c 'exec ${lib.getExe' t3code "t3"} serve --tailscale-serve'";
            Restart = "always";
          };
          Install.WantedBy = [ "graphical-session.target" ];
        };
      };
  };
}
