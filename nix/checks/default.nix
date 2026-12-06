{
  pkgs,
  nodejs,
  lint,
  system,
  npmLibrary,
}:
let
  unit = pkgs.stdenv.mkDerivation {
    pname = "resources-unit-js";
    version = "0.1.0";
    src = npmLibrary.src;
    nativeBuildInputs = [ nodejs ];
    dontBuild = true;
    doCheck = true;
    checkPhase = ''
      runHook preCheck
      cp -R ${npmLibrary.installedDependencies}/node_modules node_modules
      chmod -R u+w node_modules
      npm run build
      npm run typecheck
      npm test -- --prebuilt
      runHook postCheck
    '';
    installPhase = ''
      mkdir -p "$out"
      cat > "$out/report.json" <<EOF
      {"schemaVersion":1,"name":"unit-js","kind":"unit","status":"passed","system":"${system}","summary":"TypeScript and Vitest checks passed","artifacts":{}}
      EOF
    '';
  };
  lintCheck = lint.mkCheck {
    src = npmLibrary.src;
    name = "resources-lint";
    setup = npmLibrary.setupDependencies;
  };
in
{
  unit-js = unit;
  lint = lintCheck;
  default = pkgs.runCommand "resources-check-default" { } ''
    mkdir -p "$out/artifacts"
    ln -s ${unit} "$out/artifacts/unit-js"
    ln -s ${lintCheck} "$out/artifacts/lint"
    cat > "$out/report.json" <<EOF
    {"schemaVersion":1,"name":"default","kind":"aggregate","status":"passed","system":"${system}","summary":"Routine resources verification passed","artifacts":{"unit-js":"artifacts/unit-js/report.json","lint":"artifacts/lint/report.json"}}
    EOF
  '';
}
