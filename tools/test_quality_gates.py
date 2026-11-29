#!/usr/bin/env python3
"""Smoke-test hooks in a new disposable repo. Requires Git, R and Air 0.12.0.

Run after committing the outer workshop source. Does not restore R packages
or change the development example's Git configuration.
"""

from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent


def main():
    with tempfile.TemporaryDirectory(prefix="wombat-gates-") as directory:
        repo = Path(directory) / "participant"
        subprocess.run(
            ["bash", str(ROOT / "tools/prepare_workshop.sh"), str(repo)],
            check=True,
        )

        def run(*args, success=True, contains=None):
            result = subprocess.run(
                args, cwd=repo, text=True, capture_output=True
            )
            output = result.stdout + result.stderr
            assert (result.returncode == 0) == success, (args, output)
            assert contains is None or contains in output, (args, output)
            return output

        def restore(path):
            # Discard only the changes created by this test in its own temp repo.
            run("git", "restore", "--source=HEAD", "--staged", "--worktree", path)

        # An export must also remove files deleted from the workshop source.
        source_files = subprocess.check_output(
            ["git", "ls-files", "melb-pedestrian-forecasts"],
            cwd=ROOT, text=True,
        ).splitlines()
        expected = {
            str(Path(path).relative_to("melb-pedestrian-forecasts"))
            for path in source_files
        }
        actual = set(run("git", "ls-files").splitlines())
        assert actual == expected, (actual - expected, expected - actual)
        assert (repo / ".githooks/pre-commit").stat().st_mode & 0o111
        print("PASS: exact exported file set and executable hook")

        run("git", "config", "--local", "core.hooksPath", ".githooks")
        run("sh", ".githooks/pre-commit")
        test = repo / "tests/testthat/test-train.R"
        test.write_text(
            test.read_text()
            + '\ntest_that("perfect",{expect_equal(mape(10,10),0)})\n'
        )
        run("git", "add", "tests/testthat/test-train.R")
        run("sh", ".githooks/pre-commit", success=False)
        run("air", "format", "--no-configuration", "tests/testthat/test-train.R")
        run("sh", ".githooks/pre-commit", success=False)
        run("git", "add", "tests/testthat/test-train.R")
        run("sh", ".githooks/pre-commit")
        restore("tests/testthat/test-train.R")
        print("PASS: clean snapshot, formatting failure, index/working-copy separation")

        entry = repo / "run_pipeline.R"
        entry.write_text(entry.read_text() + "\ninvisible( 1 )\n")
        run("git", "add", "run_pipeline.R")
        run("sh", ".githooks/pre-commit", success=False)
        restore("run_pipeline.R")
        print("PASS: root R entry point is included in staged formatting checks")

        raw = repo / "data/raw/sensor_locations.csv"
        raw.write_text(raw.read_text().replace(",", ",changed,", 1))
        run("git", "add", "data/raw/sensor_locations.csv")
        run("sh", ".githooks/pre-commit", success=False, contains="Frozen raw-data")
        restore("data/raw/sensor_locations.csv")
        print("PASS: frozen-input gate")

        large = repo / "oversized.bin"
        large.write_bytes(b"x" * (6 * 1024**2))
        run("git", "add", "oversized.bin")
        run("sh", ".githooks/pre-commit", success=False, contains="exceeds 5 MiB")
        run("git", "restore", "--staged", "oversized.bin")
        large.unlink()
        print("PASS: large-file gate")

        pipe = repo / "R/native-pipe.R"
        pipe.write_text("1:3 %>% sum()\n")
        run("git", "add", "R/native-pipe.R")
        run("sh", ".githooks/pre-commit", success=False, contains="native pipe")
        run("git", "restore", "--staged", "R/native-pipe.R")
        pipe.unlink()
        print("PASS: source-policy gate")

        # Also check the CI command on an unchanged baseline.
        run("sh", "scripts/check-diff.sh", "HEAD")
        run("Rscript", "--vanilla", "scripts/seed-review.R")
        assert run("git", "diff", "--name-only").splitlines() == [
            "R/train.R", "README.md", "tests/testthat/test-train.R"
        ]
        run(
            "Rscript", "--vanilla", "scripts/seed-review.R",
            success=False, contains="clean working tree",
        )
        print("PASS: review fixture scope and dirty-tree protection")


if __name__ == "__main__":
    main()
