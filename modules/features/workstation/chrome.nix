_: {
  den.aspects.workstation.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        (pkgs.google-chrome.override { commandLineArgs = "--password-store=gnome-libsecret"; })
      ];

      programs.chromium = {
        enable = true;
        extraOpts = {
          PasswordManagerEnabled = false;
          AutofillAddressEnabled = false;
          AutofillCreditCardEnabled = false;
          SpellcheckLanguage = [
            "en-US"
            "de"
          ];
          ExtensionSettings.ghmbeldphafepmbegfdlkpapadhbakde = {
            installation_mode = "normal_installed";
            update_url = "https://clients2.google.com/service/update2/crx";
          };
        };
      };
    };
}
