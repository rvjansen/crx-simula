"""Build the native compiler and run an end-to-end test against one SDK."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile
import tempfile
import zipfile


root = Path(__file__).resolve().parents[2]
sdk = Path(sys.argv[1]).resolve(strict=True)
platform = sys.argv[2]
suffix = ".exe" if os.name == "nt" else ""
os.environ["CREXX_HOME"] = str(sdk)
os.environ["PATH"] = str(sdk / "bin") + os.pathsep + os.environ["PATH"]
dist = root / "build" / "dist"
dist.mkdir(parents=True, exist_ok=True)

with tempfile.TemporaryDirectory(dir=root / "build") as tmp:
    work = Path(tmp)

    def run(*args, **kwargs):
        return subprocess.run(args, cwd=work, check=True, **kwargs)

    # Compile Level L explicitly to bypass the driver's grammar detection.
    shutil.copyfile(root / "simula.crexx", work / "simula.crexx")
    run("rxc", "simula")
    run("rxas", "simula")
    run("crexx", "simula.crexx", "-nocompile", "-native", "-noexec")

    package = work / "package"
    package.mkdir()
    compiler = package / ("simc" + suffix)
    shutil.copy2(work / ("simula" + suffix), compiler)
    shutil.copyfile(root / "LICENSE", package / "LICENSE")
    shutil.copyfile(sdk / "LICENSE", package / "CREXX-LICENSE")

    # Run the packaged executable without the SDK on its search path.
    env = os.environ.copy()
    env.pop("CREXX_HOME")
    env["PATH"] = str(package)
    shutil.copyfile(root / "examples/recursive.sim", work / "recursive.sim")
    with (work / "recursive.rxas").open("wb") as output:
        run(compiler, "recursive.sim", stdout=output, env=env)
    run("rxas", "recursive")
    result = run("rxvm", "recursive.rxbin", stdout=subprocess.PIPE, text=True)
    if result.stdout != "5040/7\n":
        raise RuntimeError(f"Unexpected program output: {result.stdout!r}")

    # Preserve executable permissions across Actions artifact downloads.
    name = dist / ("crx-simula-" + platform)
    if suffix:
        with zipfile.ZipFile(str(name) + ".zip", "w", zipfile.ZIP_DEFLATED) as archive:
            for path in package.iterdir():
                archive.write(path, path.name)
    else:
        with tarfile.open(str(name) + ".tar.gz", "w:gz") as archive:
            for path in package.iterdir():
                archive.add(path, path.name)
