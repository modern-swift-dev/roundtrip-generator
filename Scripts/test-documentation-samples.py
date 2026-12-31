#!/usr/bin/env python3
"""Compile the Swift samples of the README and the site's guides against this checkout.

The samples of a page form one program, in order, so a sample can use what the page showed before it.
Two comments, on a line above a sample, change that:

    <!-- separate example -->        The next sample starts a new program.
    <!-- not compiled: <reason> -->  The next sample is skipped.

Samples with the title "Package.swift" are parts of a manifest and are skipped too.

The imports of a program choose the target of samples/documentation that compiles it. A program that uses
the generated Swift client imports Api, and one that uses the generated Vapor server imports App. They are
compiled against samples/swift-client and samples/swift-vapor. Every other program describes a contract. It
also runs, in an empty directory, and every contract in it is generated for all eight targets.
"""

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent
PACKAGE = ROOT / "samples/documentation"
SEPARATE = "<!-- separate example -->"
SKIPPED = re.compile(r"<!-- not compiled: .+ -->")


def programs(page):
    """The Swift programs of a page, each a list of (line number, code)."""
    result = [[]]
    skip = False
    fence = None
    for number, line in enumerate(page.read_text().splitlines(), 1):
        if fence:
            if line == "```":
                if fence["compiled"]:
                    result[-1].append((fence["line"], fence["code"]))
                fence = None
            else:
                fence["code"].append(line)
        elif line == SEPARATE:
            result.append([])
        elif SKIPPED.fullmatch(line):
            skip = True
        elif re.match(r"\s*```+\s*swift", line, re.IGNORECASE):
            title = re.fullmatch(r'```swift(?: title="([^"]+)")?', line)
            if not title:
                sys.exit(f'{page}:{number}: error: write this fence as ```swift or ```swift title="…", without indentation')
            fence = {"line": number + 1, "code": [], "compiled": not skip and title[1] != "Package.swift"}
            skip = False
        elif line.startswith("```"):
            fence = {"line": number + 1, "code": [], "compiled": False}
        elif skip and line:
            sys.exit(f"{page}:{number}: error: expected the sample that is not compiled")
    if fence:
        sys.exit(f"{page}:{fence['line']}: error: this sample has no end")
    return [program for program in result if program]


def source(page, program, function):
    """The name of the program's target, and a file with the program as a function."""
    imports, body, constants = set(), [], []
    for line, code in program:
        body.append(f'#sourceLocation(file: "{page}", line: {line})')
        for text in code:
            if re.fullmatch(r"import \w+", text):
                imports.add(text)
                text = ""
            constants += re.findall(r"^let (\w+)", text)
            body.append(text)
        body.append("#sourceLocation()")
    if "import Api" in imports:
        target = "Client"
    elif "import App" in imports:
        target = "Server"
    else:
        target = "Contracts"
        body.append(f"try generate([{', '.join(constants)}] as [Any])")
    lines = [*sorted(imports), "", f"func {function}() async throws {{", *body, "}"]
    return target, "\n".join(lines) + "\n"


def main():
    for old in PACKAGE.glob("Sources/*/*.generated.swift"):
        old.unlink()
    runs = []
    count = 0
    for page in [ROOT / "README.md", *sorted((ROOT / "Documentation/Site").rglob("*.md"))]:
        for index, program in enumerate(programs(page)):
            path = page.relative_to(ROOT)
            name = path.stem if path.stem != "index" else path.parent.name
            function = re.sub(r"\W", "_", name) + f"_{index}"
            target, code = source(path, program, function)
            file = PACKAGE / f"Sources/{target}/{function}.generated.swift"
            if file.exists():
                sys.exit(f"{path}: error: another page has the name {name}")
            # Git does not keep the directory, because it has only generated files.
            file.parent.mkdir(exist_ok=True)
            file.write_text(code)
            count += 1
            if target == "Contracts":
                runs.append((f"{path}:{program[0][0]}", function))
    entries = ",\n".join(f'"{place}": {function}' for place, function in runs)
    (PACKAGE / "Sources/Contracts/Samples.generated.swift").write_text(f"let samples: [String: Sample] = [\n{entries}\n]\n")

    build = ["swift", "build", "--package-path", PACKAGE]
    if subprocess.run(build).returncode:
        sys.exit(1)
    contracts = Path(subprocess.check_output([*build, "--show-bin-path"], text=True).strip()) / "Contracts"
    # A process for each program, because each has its own working directory.
    with ThreadPoolExecutor(max_workers=4) as pool:
        results = list(pool.map(lambda run: subprocess.run([contracts, run[0]], stdout=subprocess.DEVNULL).returncode, runs))
    if any(results):
        sys.exit(1)
    print(f"Compiled {count} programs, and ran the {len(runs)} that describe a contract.")


if __name__ == "__main__":
    main()
