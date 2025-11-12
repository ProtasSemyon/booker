{
  description = "Flutter Dev env";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };
  outputs =
    { self, nixpkgs }:
    let
      pkgs = import nixpkgs {
        system = "x86_64-linux";
        config.android_sdk.accept_license = true;
        config.allowUnfree = true;
      };

      androidEnv = (
        pkgs.androidenv.composeAndroidPackages {
          platformVersions = [
            "34"
            "35"
            "36"
          ];
          platformToolsVersion = "36.0.0";
          buildToolsVersions = [
            "34.0.0"
            "35.0.0"
            "36.0.0"
            "36.1.0"
          ];
          includeNDK = true;
          ndkVersions = [
            "28.1.13356709"
          ];
          includeSources = true;
          cmdLineToolsVersion = "19.0";
        }
      );
    in
    {
      devShell."${pkgs.stdenv.hostPlatform.system}" =
        with pkgs;
        mkShell {
          CHROME_EXECUTABLE = "${google-chrome}/bin/google-chrome-stable";

          buildInputs = [
            (android-studio.withSdk androidEnv.androidsdk)
            google-chrome
            flutter
            jdk17
            mesa-demos
          ];

          shellHook = ''
            export BASE_SDK="${androidEnv.androidsdk}/libexec/android-sdk"

            export ANDROID_SDK_ROOT="$BASE_SDK"
            export ANDROID_HOME="$BASE_SDK"
            export JAVA_HOME="${jdk17}"
            export PATH="$BASE_SDK/cmdline-tools/19.0/bin:$BASE_SDK/platform-tools:$PATH"
          '';

        };
    };
}
