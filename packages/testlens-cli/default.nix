{
  lib,
  stdenv,
  fetchFromGitHub,
  gradle_9,
  graalvmPackages,
  installAgentSkills,
  installShellFiles,
}:
let
  graalvm = graalvmPackages.graalvm-ce-musl;
  self = stdenv.mkDerivation (finalAttrs: {
    pname = "testlens";
    version = "1.2.0";

    src = fetchFromGitHub {
      owner = "testlens-app";
      repo = "cli";
      tag = "v${finalAttrs.version}";
      hash = "sha256-g9zCzkM7KXdrOI/8Byw5pAP+g4uvWKxy/rLjnR6a1l0=";
    };

    nativeBuildInputs = [
      gradle_9
      graalvm
      installAgentSkills
      installShellFiles
    ];

    # if the package has dependencies, mitmCache must be set
    mitmCache = gradle_9.fetchDeps {
      pkg = finalAttrs.finalPackage;
      data = ./deps.json;
    };

    # this is required for using mitm-cache on Darwin
    __darwinAllowLocalNetworking = true;

    gradleFlags = [ "-Dorg.gradle.java.home=${graalvm}" ];

    gradleUpdateTask = "generateResourcesConfigFile";
    gradleBuildTask = "nativeCompile";
    doCheck = false;

    installPhase = ''
      runHook preInstall

      installBin build/native/nativeCompile/testlens

      runHook postInstall
    '';

    postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      installShellCompletion --cmd testlens \
        --bash <($out/bin/testlens completion -s bash) \
        --fish <($out/bin/testlens completion -s fish)

      # Upstream's zsh output is a bash/zsh polyglot (picocli) that is meant to
      # be sourced via bashcompinit, not loaded as a native compsys completion.
      # Wrap it so that compinit finds it and delegates to the registered handler.
      installShellCompletion --zsh --name _testlens <(
        printf '%s\n' \
          '#compdef testlens' \
          "source $out/share/bash-completion/completions/testlens.bash" \
          '[[ ''${_comps[testlens]-} == "_bash_complete"* ]] && "''${=_comps[testlens]}"'
      )
    '';
  });
in
self
