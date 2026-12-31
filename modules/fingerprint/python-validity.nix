{
  lib,
  fetchFromGitHub,
  fetchurl,
  gobject-introspection,
  innoextract,
  python3Packages,
  runCommand,
  wrapGAppsNoGuiHook,
}:

let
  driver = fetchurl {
    url = "https://download.lenovo.com/pccbbs/mobiles/nz3gf07w.exe";
    sha512 = "a4a4e6058b1ea8ab721953d2cfd775a1e7bc589863d160e5ebbb90344858f147d695103677a8df0b2de0c95345df108bda97196245b067f45630038fb7c807cd";
  };

  firmware = runCommand "validity-firmware" { nativeBuildInputs = [ innoextract ]; } ''
    innoextract --output-dir extraido --include 6_07f_lenovo_mis_qm.xpfwext --collisions overwrite ${driver}
    install -Dm644 "$(find extraido -name 6_07f_lenovo_mis_qm.xpfwext -print -quit)" $out/6_07f_lenovo_mis_qm.xpfwext
  '';
in
python3Packages.buildPythonPackage rec {
  pname = "python-validity";
  version = "0.15";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "uunicorn";
    repo = "python-validity";
    tag = version;
    hash = "sha256-RflX7e6nd11pSg8mh3mjZiVGNUSdox/SKXHR4W+PhMs=";
  };

  postPatch = ''
    substituteInPlace validitysensor/init_data_dir.py \
      --replace-fail /var/run/python-validity/ /var/lib/python-validity/
    substituteInPlace validitysensor/upload_fwext.py \
      --replace-fail "firmware_home = PYTHON_VALIDITY_DATA_DIR" "firmware_home = '${firmware}'"
  '';

  nativeBuildInputs = [
    gobject-introspection
    wrapGAppsNoGuiHook
  ];

  propagatedBuildInputs = with python3Packages; [
    cryptography
    dbus-python
    pygobject3
    pyusb
    pyyaml
  ];

  dontWrapGApps = true;

  preFixup = ''
    makeWrapperArgs+=("''${gappsWrapperArgs[@]}")
    sed -i '1i #!/usr/bin/env python3' $out/share/python-validity/playground/factory-reset.py
    chmod +x $out/lib/python-validity/dbus-service $out/share/python-validity/playground/factory-reset.py
  '';

  postFixup = ''
    wrapPythonProgramsIn "$out/lib/python-validity" "$out ''${pythonPath[*]}"
    wrapPythonProgramsIn "$out/share/python-validity/playground" "$out ''${pythonPath[*]}"
  '';

  doCheck = false;

  meta = {
    description = "Controlador de los lectores de huella Validity y Synaptics";
    homepage = "https://github.com/uunicorn/python-validity";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
