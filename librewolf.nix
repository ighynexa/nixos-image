{ pkgs }:
let
  version = "162.0.1-1";
  unwrapped = pkgs.librewolf-bin-unwrapped.overrideAttrs (old: {
    inherit version;
    src = pkgs.fetchurl {
      url = "https://dl.librewolf.net/librewolf/${version}/librewolf-${version}-linux-x86_64-package.tar.xz";
      sha256 = "029657261048900c53d2fa7e90fcf093f746a1966e103e686949afd493dc60e7";
    };
    installPhase = ''
      runHook preInstall
      mkdir -p $prefix/lib $out/bin
      cp -r . $prefix/lib/librewolf-bin-${version}
      ln -s $prefix/lib/librewolf-bin-${version}/librewolf $out/bin/librewolf
      mv $out/lib/librewolf-bin-${version}/distribution/policies.json \
        $out/lib/librewolf-bin-${version}/distribution/extra-policies.json
      runHook postInstall
    '';
    passthru = old.passthru // {
      libName = "librewolf-bin-${version}";
    };
  });
in
pkgs.wrapFirefox unwrapped {
  pname = "librewolf-bin";
  extraPrefsFiles = [
    "${unwrapped}/lib/librewolf-bin-${version}/librewolf.cfg"
  ];
  extraPoliciesFiles = [
    "${unwrapped}/lib/librewolf-bin-${version}/distribution/extra-policies.json"
  ];
}
