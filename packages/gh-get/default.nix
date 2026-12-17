{
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule (finalAttrs: {
  pname = "gh-get";
  version = "2.7.1";
  src = fetchFromGitHub {
    owner = "britter";
    repo = "gh-get";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-ynU2wO/Y7Z3cTfKdGDs0RZDe4HQsu8KeLGCNc3srwqw=";
  };
  vendorHash = "sha256-MXp4WkG3tLwlHU2WqxswnAwa+wQX75x22VPGkLghrAY=";
})
