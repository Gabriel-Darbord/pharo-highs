"""Fetch the models with known answers that the tests of the binding solve.

Usage: python3 -I scripts/instances.py <directory>

The directory then holds:

- highs/ and miplib/, the files of the models
- instances.json, a list with what each file must give: the answer of the
  `highs` command of the same version, and the goal that is written in
  check/CMakeLists.txt of HiGHS or on the site of MIPLIB, or null

Nothing of it belongs in the repository. The models of HiGHS are part of its
source (MIT licence). Those of MIPLIB 2017 come from https://miplib.zib.de,
which says who made each one. Every download is compared with a SHA-256.
"""

import gzip
import hashlib
import io
import json
import math
import platform
import re
import subprocess
import sys
import tarfile
import time
import urllib.request
from pathlib import Path

VERSION = "1.16.1"
RELEASE = f"https://github.com/ERGO-Code/HiGHS/releases/download/v{VERSION}"
SOURCE = "af0596e5f0839b3bb183fa55c7bf21c7cee5bcc2ae054d17a593c3ee2c838609"
COMMANDS = {
    ("Linux", "x86_64"): (
        "x86_64-linux-gnu",
        "c642f5d8115eed942be9a94f625eef05469a36a7bb93aeb7fb428a55bd906f5f",
    ),
    ("Linux", "aarch64"): (
        "aarch64-linux-gnu",
        "7a23faa7f65e3b0cbb48e07718a72f73cf369c13cdb5e3fbab3dadd1c2417e72",
    ),
    ("Darwin", "arm64"): (
        "arm-apple",
        "697fb7cdfc653bba38a2a3b1311dc799a8d3fc8cdac5d1c963b987175215e250",
    ),
}

# With these options an answer called optimal is the best one, and not only
# near it. The tests use the same ones.
OPTIONS = {"threads": 1, "mip_rel_gap": 0, "mip_abs_gap": 0}

MIPLIB = "https://miplib.zib.de/WebData/instances"
# The SHA-256 of the file and the best goal, from
# https://miplib.zib.de/downloads/miplib2017-v37.solu
MIPLIB_MODELS = {
    "22433": ("bf1d9bf9427c43e02b1fd93e7e0c8298f71b5c7a6beaa440b58eeb725b6b86f2", 21477),
    "23588": ("7c94abc1aae206cef54c43107f1493d027719b1b4f3b9dfcbfaf0d5fa66a129b", 8090),
    "air05": ("8e03d2b90834dc1fe15c908247fdd8baf76e208aa310508caa0734e5245692cc", 26374),
    "aflow30a": ("ba6520c55a5e7449dfa2f5992b855715470e778f5ec986ce19b9a0ad60b00b61", 1158),
    "beasleyC3": ("37350bc46bdb84a6373e9044eb3d0d65202427fe2bcba64ed282f894699d75dd", 754),
    "blend2": ("f184964447dce4b84ee4ebd8a0144df767319801e99923da53d1b548472cf820", 7.598985),
    "fiber": ("b98f129da74824fdfcf60b64d2221b41adf29616cd8bf34b3605ada94a55d9f1", 405935.18),
    "gr4x6": ("ecb539938284a6453b8b94f47dfdd88d635e47cfd2977365f7246bb62ed562c7", 202.35),
    "khb05250": ("a8b339fb71e03200b6ec54af2e318dd65836c7c23215561e8f92dfd765ce5d68", 106940226),
    "misc07": ("7991b258632d4ea293e125bf067647eb3fe5705fd4e74973e812ea201163a12d", 2810),
    "mod010": ("e41ed01bfa1a3180e8180e35617319564516bc932296d537358933b87483891e", 6548),
    "mod011": ("73ab054b046a80b84201b156884d888d08cf3d896edbf75c4121efbf883ab6c3", -54558535.59),
    "neos-1425699": ("66f7ae93f5715a025ebc2d2ff9b90abdd62b7bd1edefc48307ec38c19d9e722e", 3179698977),
    "p0201": ("2ecd7f035c546453ffd5e4fe12cf41c111be192411c4cb7e268b3c8ba81e5335", 7615),
    "p200x1188c": ("edf0cc0c502379119a65005b5c9a59ad242211598b1741e7fd9f9376b11bc30f", 15078),
    "prod1": ("1c697cbbb32d3eaf7b1cb6893eae50293edfe0f4b4d989a36925a37906fe367e", -56),
    "qnet1": ("abc872bf8251b7ec97d25a391acfeeb8ea293087ce0be428494bfec2c9181644", 16029.692681),
    "ran13x13": ("ddf6f7b055f8cc7442c39a5f3853c3813a8b1f18ae66378d752938337b9cc579", 3252),
    "rentacar": ("b1b0100358008c174e318a75ed0724989b619d2a4b99130ab2be6ca79db92f8c", 30356760.983793),
    "rout": ("85e9cbff3baf54aec897ba0d57679929482c8ab039164aa22639261ee4fac0a9", 1077.56),
}


def fetch(address, digest):
    for attempt in range(4):
        try:
            with urllib.request.urlopen(address, timeout=120) as answer:
                data = answer.read()
            break
        except OSError:
            if attempt == 3:
                raise
            time.sleep(5 * 2**attempt)
    found = hashlib.sha256(data).hexdigest()
    if found != digest:
        sys.exit(f"{address} has the SHA-256 {found}, and not {digest}")
    return data


def fetch_command(directory):
    system, digest = COMMANDS[platform.system(), platform.machine()]
    name = f"highs-{VERSION}-{system}-static-mit.tar.gz"
    with tarfile.open(fileobj=io.BytesIO(fetch(f"{RELEASE}/{name}", digest))) as archive:
        data = archive.extractfile("bin/highs").read()
    command = directory / "highs-command"
    command.write_bytes(data)
    command.chmod(0o755)
    return command


def fetch_highs_models(directory):
    """Write the models of the check of HiGHS, and answer its CMakeLists.txt."""
    directory.mkdir(exist_ok=True)
    source = fetch(f"{RELEASE}/source-archive.tar.gz", SOURCE)
    with tarfile.open(fileobj=io.BytesIO(source)) as archive:
        for member in archive:
            path = Path(member.name)
            if member.isfile() and path.parts[-3:-1] == ("check", "instances") and path.suffix in (".mps", ".lp"):
                (directory / path.name).write_bytes(archive.extractfile(member).read())
            if path.parts[-2:] == ("check", "CMakeLists.txt"):
                lists = archive.extractfile(member).read().decode()
    return lists


def fetch_miplib_models(directory):
    directory.mkdir(exist_ok=True)
    for name, (digest, _) in MIPLIB_MODELS.items():
        packed = fetch(f"{MIPLIB}/{name}.mps.gz", digest)
        (directory / f"{name}.mps").write_bytes(gzip.decompress(packed))


def solve(command, options, file):
    """What the command says: a status and a goal, or that it cannot read the file."""
    run = subprocess.run(
        [command, "--options_file", options, file],
        capture_output=True,
        text=True,
        cwd=options.parent,
    )
    output = run.stdout
    if "Error loading file" in output:
        return {"status": "unreadable", "goal": None}
    if "Setting model status to Solve error" in output:
        # HiGHS checks its own answer, and takes it back when it breaks a rule.
        return {"status": "Solve error", "goal": None}
    status = re.search(r"^(?:Model status +:|  Status) +(.+)$", output, re.M)
    if status is None:
        # The command stops early when bounds contradict each other.
        if "inconsistent bound(s): infeasible" not in output:
            sys.exit(f"No status for {file}:\n{output}")
        return {"status": "Infeasible", "goal": None}
    status = status.group(1).strip()
    goal = re.search(r"^(?:Objective value +:|  Primal bound) +(\S+)$", output, re.M)
    return {"status": status, "goal": float(goal.group(1)) if status == "Optimal" else None}


def written_answers(lists):
    """From the name of a model to the answer that CMakeLists.txt gives: a word, or the digits of the goal."""
    answers = {}
    for name, answer in re.findall(r'^ +"([\w-]+)\\;\s*(?:\d+\\;(?=\s*-?\d))?\s*([^"]*?)(?:\\;)?"', lists, re.M):
        digits = re.search(r"-?\d+(\.\d+)?", answer)
        answers.setdefault(name, float(digits.group()) if digits else answer.strip())
    return answers


def with_exponent(digits, goal):
    """The file gives 5.50 for a goal of 5.50e+03: it compares the text only."""
    if goal == 0 or digits == 0:
        return digits
    return digits * 10.0 ** (math.floor(math.log10(abs(goal))) - math.floor(math.log10(abs(digits))))


def main():
    directory = Path(sys.argv[1]).resolve()
    directory.mkdir(parents=True, exist_ok=True)
    command = fetch_command(directory)
    options = directory / "options.txt"
    options.write_text("".join(f"{name} = {value}\n" for name, value in OPTIONS.items()))
    written = written_answers(fetch_highs_models(directory / "highs"))
    fetch_miplib_models(directory / "miplib")

    cases = []
    for file in sorted((directory / "highs").iterdir()):
        answer = solve(command, options, file)
        known = written.get(file.stem)
        if isinstance(known, str) and known.capitalize() != answer["status"]:
            sys.exit(f"{file.name} is {answer['status']}, and CMakeLists.txt says {known}")
        goal = with_exponent(known, answer["goal"]) if isinstance(known, float) else None
        cases.append({"file": f"highs/{file.name}", **answer, "written": goal})
    for name, (_, goal) in MIPLIB_MODELS.items():
        answer = solve(command, options, directory / "miplib" / f"{name}.mps")
        cases.append({"file": f"miplib/{name}.mps", **answer, "written": goal})

    (directory / "instances.json").write_text(json.dumps(cases, indent=1))
    print(len(cases), "models,", sum(case["written"] is not None for case in cases), "with a written goal")


if __name__ == "__main__":
    main()
