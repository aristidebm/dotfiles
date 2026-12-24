{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule {
  name = "sesh";
  src = fetchFromGitHub {
    owner = "joshmedeski";
    repo = "sesh";
    rev = "main";
    hash = "sha256-jRMRI5ikGot7oG7m0x2WMGTfwbvnjNPKt7s2Jv9mEJY=";
  };
  # I don't need unit test to pass before installation
  doCheck = false;
  vendorHash = "sha256-eJeNiYoRoAiCtjrtWmukE4um0G8OX9dHdb4bz/EBFIY=";
  meta = {
    description = "Sesh, the smart multiplexer session manager";
    mainProgram  = "sesh";
    homepage = "https://github.com/joshmedeski/sesh";
    license = lib.licenses.mit;
  };
}
