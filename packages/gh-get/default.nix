{
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule (finalAttrs: {
  pname = "gh-get";
  version = "2.7.0";
  src = fetchFromGitHub {
    owner = "britter";
    repo = "gh-get";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-FciEltMgPmNFwpK+oGASc99OE9oKQiDfFjzgHPCEq7g=";
  };
  vendorHash = "sha256-MXp4WkG3tLwlHU2WqxswnAwa+wQX75x22VPGkLghrAY=";
})
