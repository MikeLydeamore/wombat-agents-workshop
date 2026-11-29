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

        def run(*args, success=True, contains=None, input=None):
            result = subprocess.run(
                args, cwd=repo, text=True, capture_output=True, input=input
            )
            output = result.stdout + result.stderr
            assert (result.returncode == 0) == success, (args, output)
            assert contains is None or contains in output, (args, output)
            return output

        run("git", "config", "user.name", "Workshop check")
        run("git", "config", "user.email", "check@example.invalid")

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
        baseline = run("git", "rev-parse", "HEAD").strip()
        test = repo / "tests/testthat/test-train.R"
        test.write_text(
            test.read_text()
            + '\ntest_that("perfect",{expect_equal(mape(10,10),0)})\n'
        )
        run("git", "add", "tests/testthat/test-train.R")
        run("git", "commit", "-m", "Add unformatted test", success=False)
        assert run("git", "rev-parse", "HEAD").strip() == baseline
        run("air", "format", "tests/testthat/test-train.R")
        run("sh", ".githooks/pre-commit")  # The simple hook checks working files.
        run("git", "add", "tests/testthat/test-train.R")
        run("git", "commit", "-m", "Add formatted test")
        assert not run("git", "status", "--short")
        print("PASS: rejected commit, format, stage and successful commit")
        # Reset only this disposable repository's test-created commits.
        run("git", "reset", "--hard", baseline)

        entry = repo / "run_pipeline.R"
        entry.write_text(entry.read_text() + "\ninvisible( 1 )\n")
        run("sh", ".githooks/pre-commit", success=False)
        run("git", "restore", "run_pipeline.R")
        print("PASS: formatting hook includes the root R entry point")

        # Broader safeguards remain in CI's diff checker, outside the hook.
        raw = repo / "data/raw/sensor_locations.csv"
        raw.write_text(raw.read_text().replace(",", ",changed,", 1))
        run("git", "add", "data/raw/sensor_locations.csv")
        run("git", "commit", "-m", "Exercise CI raw-data check")
        run("sh", "scripts/check-diff.sh", baseline,
            success=False, contains="Frozen raw-data")
        run("git", "reset", "--hard", baseline)
        print("PASS: CI frozen-input check")

        large = repo / "oversized.bin"
        large.write_bytes(b"x" * (6 * 1024**2))
        run("git", "add", "oversized.bin")
        run("git", "commit", "-m", "Exercise CI size check")
        run("sh", "scripts/check-diff.sh", baseline,
            success=False, contains="exceeds 5 MiB")
        run("git", "reset", "--hard", baseline)
        print("PASS: CI large-file check")

        pipe = repo / "R/native-pipe.R"
        pipe.write_text("1:3 %>% sum()\n")
        run("Rscript", "--vanilla", "scripts/check-source.R",
            success=False, contains="native pipe")
        pipe.unlink()
        print("PASS: separate source-policy check")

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
        run("air", "format", "tests/testthat/test-train.R")
        assert run("git", "diff", "--", "tests/testthat/test-train.R").count("@@ -") == 2
        run("git", "add", "-p", "tests/testthat/test-train.R", input="n\ny\n")
        selected = run("git", "diff", "--cached")
        assert "expect_equal(mape(c(0, 100), c(999, 90)), 10)" in selected
        staged_file = run("git", "show", ":tests/testthat/test-train.R")
        assert "MAPE_THRESHOLD_BOURKE <- 17\n" in staged_file
        assert "MAPE_THRESHOLD_BOURKE <- 25\n" not in staged_file
        run("git", "restore", "R/train.R", "README.md", "tests/testthat/test-train.R")
        assert not run("git", "diff")
        assert "MAPE_THRESHOLD_BOURKE <- 17" in (repo / "tests/testthat/test-train.R").read_text()
        assert "~ dow + month + location_id" in (repo / "R/train.R").read_text()
        assert run("git", "diff", "--cached") == selected
        print("PASS: select the wanted hunk, remove rejected edits, retain the staged test")


if __name__ == "__main__":
    main()
