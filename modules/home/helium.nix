{ inputs, ... }:
let
  extensionIds = {
    videoSpeedController = "nffaoalbilbmmfgbnbgppjihopabppdk";
    sponsorBlock = "mnjggcdmjocbbbhaepdhchncahnbgone";
  };

  policies = {
    DefaultGeolocationSetting = 2; # Block geolocation everywhere
    DefaultSearchProviderEnabled = true;
    DefaultSearchProviderName = "Google";
    DefaultSearchProviderKeyword = "google.com";
    DefaultSearchProviderSearchURL = "https://www.google.com/search?q={searchTerms}";
    DefaultSearchProviderSuggestURL =
      "https://www.google.com/complete/search?client=chrome&q={searchTerms}";
    DefaultSearchProviderIconURL =
      "https://www.gstatic.com/images/branding/searchlogo/ico/favicon.ico";
    RestoreOnStartup = 5; # New tab page
    ExtensionInstallForcelist = [
      extensionIds.videoSpeedController
      extensionIds.sponsorBlock
    ];
  };

  preferences = {
    browser = {
      show_forward_button = false;
      theme = {
        color_scheme2 = 2;
        follows_system_colors = false;
        is_grayscale2 = true;
      };
    };
    bookmark_bar = {
      show_on_all_tabs = false;
      show_tab_groups = false;
    };
    helium = {
      browser = {
        centered_location_bar = true;
        layout = 2;
        minimal_location_bar = true;
        rounded_frame = false;
        show_avatar_button = false;
        show_back_button = false;
        show_extensions_button = true;
        show_reload_button = false;
        vertical_right_aligned = true;
        zen_mode = true;
        zen_mode_sidebar_pinned = false;
        zen_mode_top_chrome_pinned = false;
      };
      completed_onboarding = true;
      services = {
        bangs = false;
        user_consented = true;
      };
    };
    ntp = {
      custom_background_inspiration = false;
      custom_background_local_to_device = false;
      num_personal_suggestions = 8;
      shortcust_visible = false;
      shortcuts_auto_removal_disabled = true;
    };
    session.restore_on_startup = 5;
    extensions.pinned_extensions = [ extensionIds.videoSpeedController ];
  };

  localState = {
    browser.enabled_labs_experiments = [
      "hide-crashed-bubble"
      "hide-tab-close-buttons"
    ];
    helium.widevine_consent = true;
  };

  extensionSettings = builtins.fromJSON (builtins.readFile ./helium-extension-settings.json);

  managedSettings = pkgs: pkgs.writeText "helium-managed-settings.json" (builtins.toJSON {
    inherit preferences localState extensionSettings;
  });

  applySettings = pkgs:
    pkgs.writeShellApplication {
      name = "helium-apply-managed-settings";
      runtimeInputs = with pkgs; [
        (python3.withPackages (ps: [ ps.plyvel ]))
        procps
      ];
      text = ''
        if pgrep -f '/opt/helium/helium' >/dev/null 2>&1; then
          exit 0
        fi

        python3 ${./helium-apply-settings.py} ${managedSettings pkgs} "$HOME/.config/net.imput.helium"
      '';
    };
in
{
  flake.modules.nixos.helium = {
    nixpkgs.overlays = [ inputs.helium.overlays.default ];

    environment.etc."chromium/policies/managed/helium.json".text = builtins.toJSON policies;
  };

  flake.modules.homeManager.helium = { pkgs, lib, ... }:
    let
      apply = applySettings pkgs;
    in
    {
      home.packages = [
        (pkgs.helium.overrideAttrs (old: {
          postFixup = (old.postFixup or "") + ''
            wrapProgram "$out/bin/helium" \
              --run '${apply}/bin/helium-apply-managed-settings || true'
          '';
        }))
      ];

      home.activation.heliumManagedSettings =
        lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run ${apply}/bin/helium-apply-managed-settings
        '';
    };
}
