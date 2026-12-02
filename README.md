![Version](https://img.shields.io/static/v1?label=aimless-summary-table-extraction&message=0.3&color=brightcolor)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

# Extract summary tables from aimless.log files

## What is this?

Four bash functions that ease access to the summary statistics in the aimless log files after processing diffraction images with `autoxds` and `multiscale.sh`.
The script `autoxds` by Dr. Ana Gonzalez wraps around the programs `XDS`, `pointless`, `aimless`, and `ctruncate` to ease the processing of diffraction images.
It was written for the Structural Molecular Biology (SMB) server at the Stanford Synchrotron Radiation Lightsource (SSRL).
The companion script `multiscale.sh` scales and merges several datasets.

| Function                   | Reads                                      | Renames a directory? | File            |
|:---------------------------|:-------------------------------------------|:---------------------|:----------------|
| `summary`                  | `<filestem>_<run>_xds/<filestem>_<run>_aimless.log` | No          | `summary.sh` |
| `summary-rename-dir`       | the same log file                          | Yes, the `<filestem>_<run>_xds` directory | `summary-rename-dir.sh` |
| `merge-summary`            | `merge/merge_aimless.log`                  | No                   | `merge-summary.sh` |
| `merge-summary-rename-dir` | the same log file                          | Yes, the `merge` directory | `merge-summary-rename-dir.sh` |

Each function prints the summary table to the terminal and writes it to a text file for further formatting.
Each function also accepts optional labels on the command line.
The labels are built into the name of the summary file.
The two `rename-dir` variants build the same labels into the name of the output directory so that the summary file is easy to match to its directory.

## The problem

The summary table in the aimless.log file from the scaling and merging of X-ray diffraction images provides an overview from which to decide whether to reprocess the diffraction images with a different high-resolution limit.
Accessing this summary table is simple using the search facility in Vim.
It is more laborious to use other text editors.

However, loading the file into Vim and entering the command takes time.
I sought a faster approach using the command line when processing many datasets.
For example, when testing different resolution limits, the up arrow key can rerun the bash function.
The command line dominates this kind of iterative work.

There is a second problem.
When `autoxds` is rerun, it renames the existing output directory with the prefix `old_`.
On the second rerun, the oldest directory is deleted.
Likewise, `multiscale.sh` renames an existing `merge` directory to `merge_old`.
A result worth keeping can therefore be lost after two reruns.
Renaming the directory with descriptive labels takes it out of this rotation.

## The solution

Bash functions that are sourced on log in to a bash shell and thus always ready.

## Installation

1. Copy the contents of the four `.sh` files into a `.bashFunctions` file in your home directory. Alternatively, source the files in place by adding lines like `source ~/path/to/aimless-summary-table-extraction/summary.sh` to `.bashFunctions`.
2. Source `.bashFunctions` from your `.bash_profile` file.
3. Invoke the bash shell by entering `bash` if you are not already in bash. The functions were tested in bash.

## How the labels work

- Labels are optional for `summary` and `merge-summary`. At least one label is required for the two `rename-dir` variants because there would otherwise be nothing to rename the directory to.
- Several labels are joined with underscores.
- Any character in a label that is not a letter, digit, period, plus sign, or hyphen is replaced by a hyphen. A label with a space or a slash cannot break the file name.

| Command                                    | Summary file                              | Directory after the command |
|:-------------------------------------------|:------------------------------------------|:----------------------------|
| `summary 3161 1`                           | `3161aimlessRun1Summary.txt`              | `3161_1_xds` (unchanged)    |
| `summary 3161 1 native 1.34A`              | `3161aimlessRun1_native_1.34A_Summary.txt` | `3161_1_xds` (unchanged)   |
| `summary-rename-dir 3161 1 native 1.34A`   | `3161aimlessRun1_native_1.34A_Summary.txt` | `3161_1_native_1.34A_xds`  |
| `merge-summary`                            | `mergeAimlessSummary.txt`                 | `merge` (unchanged)         |
| `merge-summary xtal1-3 1.8A`               | `mergeAimless_xtal1-3_1.8A_Summary.txt`   | `merge` (unchanged)         |
| `merge-summary-rename-dir xtal1-3 1.8A`    | `mergeAimless_xtal1-3_1.8A_Summary.txt`   | `merge_xtal1-3_1.8A`        |

## Usage

All four functions are run from the folder that holds the images and the output subfolders.
The `more` file viewer displays the extracted table in the terminal.
Enter the spacebar to advance, `b` to go in reverse, and `q` to quit the viewer.

### summary

```bash
summary <image filestem> <run number> [label ...]
```

The log file is assumed to be `<filestem>_<run-number>_xds/<filestem>_<run-number>_aimless.log`.

### summary-rename-dir

```bash
summary-rename-dir <image filestem> <run number> <label> [label ...]
```

This function writes the same summary file as `summary` and then renames `<filestem>_<run-number>_xds` to `<filestem>_<run-number>_<labels>_xds`.

### merge-summary

```bash
merge-summary [label ...]
```

The log file is assumed to be `merge/merge_aimless.log`.
No file stem or run number is needed because `multiscale.sh` always uses the name `merge`.

### merge-summary-rename-dir

```bash
merge-summary-rename-dir <label> [label ...]
```

This function writes the same summary file as `merge-summary` and then renames `merge` to `merge_<labels>`.

### Safeguards in the rename-dir variants

- The directory is renamed only after the summary file has been written. If the log file is missing or has no summary table, the directory is left alone.
- An existing directory is never overwritten. If both the original and the labeled directory exist, as happens after a rerun, the function stops and asks for different labels.
- The command can be repeated. If the directory already carries the labels, the function reads the log file from the renamed directory and rewrites the summary file.
- The files inside the directory keep their names. For example, the log file is still `3161_1_aimless.log` inside `3161_1_native_1.34A_xds`.
- `merge-summary-rename-dir old` is refused because `merge_old` is the name that `multiscale.sh` replaces on a rerun.

## Tutorials

### Tutorial 1: Find the resolution limit of a single dataset

The image file stem is `3161`.
The aimless log file resides in the subfolder `3161_1_xds`.
The aimless log file name is `3161_1_aimless.log`.

1. Navigate to the folder with the images and the `autoxds` output subfolders.
2. Extract the summary table.

```bash
summary 3161 1
```

3. Read the estimates of the resolution limits in the table. An example table is shown below.
4. Rerun `autoxds` with a new high-resolution limit, press the up arrow key to recall the `summary` command, and compare.

Easy-peasy!

### Tutorial 2: Keep the summaries from several resolution limits

Without labels, each call of `summary 3161 1` overwrites `3161aimlessRun1Summary.txt`.
Add a label to keep one summary file per trial.

```bash
summary 3161 1 1.34A
# rerun autoxds with a high-resolution limit of 1.38 Angstroms
summary 3161 1 1.38A
ls 3161aimlessRun1*
# 3161aimlessRun1_1.34A_Summary.txt  3161aimlessRun1_1.38A_Summary.txt
```

### Tutorial 3: Protect a good run from the old_ rotation

You are satisfied with the processing at 1.34 Angstroms and want to keep the output directory through later reruns.

```bash
summary-rename-dir 3161 1 native 1.34A
# Wrote 3161aimlessRun1_native_1.34A_Summary.txt
# Renamed 3161_1_xds to 3161_1_native_1.34A_xds
```

The summary file and the directory now share the labels `native_1.34A`.
A later rerun of `autoxds` starts a fresh `3161_1_xds` directory.
The labeled directory no longer has the name that `autoxds` rotates.

### Tutorial 4: Inspect a merge from multiscale.sh

1. Run `multiscale.sh` in the folder with the datasets. It writes `merge/merge_aimless.log`.
2. Extract the summary table of the merged data.

```bash
merge-summary
```

3. Add labels to keep the summaries from different combinations of datasets.

```bash
merge-summary xtal1-3
# rerun multiscale.sh with a fourth crystal
merge-summary xtal1-4
```

### Tutorial 5: Protect a good merge from the merge_old rotation

```bash
merge-summary-rename-dir xtal1-3 1.8A
# Wrote mergeAimless_xtal1-3_1.8A_Summary.txt
# Renamed merge to merge_xtal1-3_1.8A
```

The next run of `multiscale.sh` starts a fresh `merge` directory and leaves `merge_xtal1-3_1.8A` alone.

## Example of extracted table



```bash
<!--SUMMARY_BEGIN--> $TEXT:Result: $$ $$
Summary data for        Project: XDSproject Crystal: XDScrystal Dataset: XDSdataset

                                           Overall  InnerShell  OuterShell
Low resolution limit                       32.87     32.87      1.36
High resolution limit                       1.34      7.34      1.34

Rmerge  (within I+/I-)                     0.028     0.023     1.064
Rmerge  (all I+ and I-)                    0.029     0.023     1.124
Rmeas (within I+/I-)                       0.031     0.025     1.190
Rmeas (all I+ & I-)                        0.030     0.025     1.191
Rpim (within I+/I-)                        0.013     0.011     0.526
Rpim (all I+ & I-)                         0.010     0.010     0.386
Rmerge in top intensity bin                0.022        -         - 
Total number of observations               96519       613      4140
Total number unique                         9795        80       461
Mean((I)/sd(I))                             24.2      66.0       1.7
Mn(I) half-set correlation CC(1/2)         1.000     0.999     0.765
Completeness                                99.7      99.4      97.9
Multiplicity                                 9.9       7.7       9.0
Mean(Chi^2)                                 0.89      0.82      0.77

Anomalous completeness                      99.6     100.0      94.5
Anomalous multiplicity                       5.2       5.6       4.8
DelAnom correlation between half-sets     -0.184     0.200    -0.001
Mid-Slope of Anom Normal Probability       0.914       -         -  

The anomalous signal appears to be weak so anomalous flag was left OFF

Estimates of resolution limits: overall
   from half-dataset correlation CC(1/2) >  0.30: limit =  1.34A  == maximum resolution
   from Mn(I/sd) >  1.50:                         limit =  1.34A  == maximum resolution
   from Mn(I/sd) >  2.00:                         limit =  1.38A 

Estimates of resolution limits in reciprocal lattice directions:
  Along h k plane
   from half-dataset correlation CC(1/2) >  0.30: limit =  1.34A  == maximum resolution
   from Mn(I/sd) >  1.50:                         limit =  1.34A  == maximum resolution
  Along l axis
   from half-dataset correlation CC(1/2) >  0.30: limit =  1.34A  == maximum resolution
   from Mn(I/sd) >  1.50:                         limit =  1.37A 

Anisotropic deltaB (i.e. range of principal components), A^2:  1.94

Average unit cell:    38.99   38.99  143.00   90.00   90.00  120.00
Space group: H 3 2
Average mosaicity:   0.20

Minimum and maximum SD correction factors: Fulls   0.27   2.82 Partials   0.00   0.00

$$ <!--SUMMARY_END-->
```

Looks like I need to reprocess with a dmin of 1.333 Angstroms to get a  Mn(I/sd) ~  1.5.

## Testing

The test suite checks the four functions against mock aimless log files.
Each test runs in a fresh temporary directory, and the `more` pager is replaced by a stub.
The tests never touch real data and never wait for a keypress.

### Prerequisites

- [bats-core](https://github.com/bats-core/bats-core) to run the tests.
- [kcov](https://github.com/SimonKagstrom/kcov) to measure the line coverage.
- [shellcheck](https://www.shellcheck.net) for linting. This one is optional.

```bash
make install-test-deps   # runs: brew install bats-core kcov shellcheck
```

### Quick start

```bash
cd aimless-summary-table-extraction
make test
```

### Available make targets

| Target                   | What it does                                                    |
|:-------------------------|:----------------------------------------------------------------|
| `make help`              | List the targets.                                               |
| `make test`              | Run all 51 tests.                                               |
| `make test-unit`         | Run the 45 unit tests in `tests/unit`.                          |
| `make test-integration`  | Run the 6 integration tests in `tests/integration`.             |
| `make coverage`          | Run all of the tests under kcov and print the line coverage.    |
| `make coverage-html`     | Build the HTML report in `coverage/index.html`.                 |
| `make coverage-check`    | Fail if the line coverage is below 90%.                         |
| `make lint`              | Run `bash -n` and, when installed, `shellcheck` on the sources. |
| `make clean`             | Remove the coverage reports.                                    |
| `make install-test-deps` | Install bats-core, kcov, and shellcheck with Homebrew.          |

### Layout of the tests

| Path                                          | Contents                                                        |
|:----------------------------------------------|:----------------------------------------------------------------|
| `tests/test_helper.bash`                      | Shared setup, the `more` stub, and the fixture helpers.         |
| `tests/fixtures/aimless_with_summary.log`     | Mock log file with a summary table.                             |
| `tests/fixtures/aimless_no_summary.log`       | Mock log file that ends before the summary table.               |
| `tests/unit/test_summary.bats`                | Unit tests for `summary`.                                       |
| `tests/unit/test_summary_rename_dir.bats`     | Unit tests for `summary-rename-dir`.                            |
| `tests/unit/test_merge_summary.bats`          | Unit tests for `merge-summary`.                                 |
| `tests/unit/test_merge_summary_rename_dir.bats` | Unit tests for `merge-summary-rename-dir`.                    |
| `tests/integration/test_workflow.bats`        | Rerun scenarios that use several functions together.            |

### Running specific tests

```bash
bats tests/unit/test_summary.bats                 # one file
bats tests/unit --filter "label"                  # tests whose names contain "label"
bats tests/integration --filter "survives"        # the rerun rotation tests
```

### Coverage

```bash
make coverage        # prints the line coverage
make coverage-html   # then open coverage/index.html
make coverage-check  # fails below 90%
```

### Writing a new test

1. Add a `@test` block to the matching file in `tests/unit`, or to `tests/integration/test_workflow.bats` if the test uses more than one function.
2. Build the input with `make_run <stem> <run>` or `make_merge`. Pass `aimless_no_summary.log` as the last argument to get a log file without a table.
3. Call the function with `run`, and then check `$status`, `$output`, and the files on disk.

```bash
@test "summary: a label with a plus sign is kept" {
    make_run 3091 1
    run summary 3091 1 Se+native
    [ "$status" -eq 0 ]
    assert_is_summary_table 3091aimlessRun1_Se+native_Summary.txt
}
```

### Continuous integration

The suite needs only bash, bats-core, and standard Unix tools, so it runs unchanged on a GitHub Actions `ubuntu-latest` or `macos-latest` runner.
Install bats-core in the workflow, and then run `make test` and `make lint`.

## Update history

|Version      | Changes                                                                                                                                                                         | Date                 |
|:-----------|:------------------------------------------------------------------------------------------------------------------------------------------|:--------------------|
| Version 0.1 |   Added badges, funding, and update table.  Initial commit.                                                                                                                | 2024 November 20  |
| Version 0.2 |   Added optional labels to summary. Added summary-rename-dir, merge-summary, and merge-summary-rename-dir. Added tutorials.                                    | 2026 December 2   |
| Version 0.3 |   Added a bats test suite, a Makefile, and a Testing section.                                                                                                  | 2026 December 2   |

## Sources of funding

- NIH: R01 CA242845
- NIH: R01 AI088011
- NIH: P30 CA225520 (PI: R. Mannel)
- NIH: P20 GM103640 and P30 GM145423 (PI: A. West)
