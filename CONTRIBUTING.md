# Contributing to SHORK 486

For the most part, the SHORK project needs testing testing testing! Testing SHORK to make sure it works on the intended hardware and meets your needs is critical and the best way to help out. Try it and give your opinion, noting down what you found and what you would like to see.



## Generative AI policy

### Commits & pull requests

As you may have seen in the README, the SHORK 486 Operating System is developed under a policy of **no LLM-generated code or documentation, and no AI-generated images**. LLM or LLM-assisted contributions will be turned away. If you disagree with this policy, you are welcome to fork the repository and make whatever modification you wish, but such changes will not be permitted upstream.

### GitHub issues

For the sake of not turning away bug reports or suggestions with otherwise potential merit, GitHub issues created with suspected AI assistance (especially for translation) will not necessarily be turned away. But similar to [NetBSD's guidelines](https://www.netbsd.org/developers/commit-guidelines.html), such issues will be considered "tainted" and subject to scrutiny and most likely a reimplementation of any proposed fix.



## Processes

Work in progress!

### Adding new bundled software

I would recommend suggesting what software you would like to see as a GitHub issue. But should you want to try having a crack at it yourself, below is the general blueprint. Please note that the following general RAM requirements:
* It should *ideally* work with between 8 to 16MiB physical memory plus 8MiB swap. 16MiB would be already luxurious for a lot of 486-era systems.
* It cannot require more than 32MiB physical memory plus 8MiB swap.

#### `build.sh`

1. Create `PROG_SRC` and `PROG_VER` variables under the "Target software/feature versions" section.
    * If intending to clone a Git repository, `PROG_SRC` should be its web URL.
    * If intending to download a tarball, `PROG_SRC` should be its web URL but excluding the file name itself.
2. Create an `INCLUDE_YOUR_PROGRAM` variable under the "Build parameters/arguments" section. Its default value should almost always be `false`.
3. Create an if statement that will trigger the program's source download and compilation if `INCLUDE_PROG` is `true` under the "Compile bunlded programs" section.
4. Try calling `get_prog_git()` or `get_prog_tar()` to handle downloading and compiling the program for you.
    * If you need to patch the source code before compiling, you may supply a patch file as a function parameter. If you must, you may modify `get_prog_[git/tar]()` by adding new code under "Apply any desired patches" inside them to make small `sed` patches and customisation.
    * If your program does not follow the typical GNU-style compilation process, you may create a dedicated `get_prog()` function under the "Bundled software building" section instead.
5. If the program installs files that you deem non-essential, you may add to `trim_fat()` to move/remove them.
6. Add an entry to `copy_licences()` to copy the program's licence file and include it in `manifest.csv`.
7. Add an entry to `get_installed_progs_feats()` so that the program shows up in the after-build report.
8. Add an entry to `get-vers.sh` so that the script can let us know what the latest version of the software is.

#### `config.sh`

* Create an `INCLUDE_YOUR_PROGRAM` variable near the top with the others. It must be `false`.
* Add an entry to `save_env()` so that the variable will be saved into the result `.env` file.
* Add an entry to `set_mini_vars()` that sets the variable to `false`. Mini builds should not include any optional software in any circumstance.
* Add an entry to any other relevant `set_*_vars()` functions you wish to create build type defaults for. Otherwise, this will become a custom-only option.
    * If you added an entry to `set_default_vars()` but it requires networking, be sure to also add an entry and set it to `false` in `set_offline_vars()`. Offline builds are pegged to Default builds but with no networking features or programs.
* Add an entry to the `BUNDLED_SOFTWARE` list so that the program will appear as an option when configuring a custom build. If the program is to be included in a default build, please indicate this via adding a `*` (asterisk) in front of the program description.
* If this program has a hard requirement for other bundled software or options, add to `set_bundled_prereqs()` to make sure said requirements are set to `true`. Also add one or more entries to the `CONFLICTS` list so that a user making a custom build that's missing any requirements can be informed of the issue(s) and make corrections.
    * If there is a soft (suggested) or partial requirement for other bundled software or options, add one or more entries to the `ADVISORIES` list instead.
