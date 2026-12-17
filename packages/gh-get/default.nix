{
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule rec {
  pname = "gh-get";
  version = "2.6.0";
  src = fetchFromGitHub {
    owner = "britter";
    repo = "gh-get";
    rev = "v${version}";
    sha256 = "sha256-O4JMi2Szy1Ip5PfhcsmjTXqiUcGfzN5a04mDzMZ9Z6M=";
  };
  vendorHash = "sha256-lKcfXbwxD5Alu7i5SUBvVwm0C4Q/TJ7oTiYbL+3/FGo=";
}
