# My Machine :)

Rebuilds my ideal MacOS setup on a new one!

It installs:

- Homebrew, if missing
- Neovim (the best! ya know)
- Bun, if missing (don't come at me for this...I've been following the project for too long not to use it)
- Oh My Pi (`omp`) (currently my favorite agent harness)
- `sho`, my custom recursive file viewer
outputs like this:
````
my-machine/
├── bin/
│   └── sho
├── scripts/
│   ├── bootstrap-macos.sh
│   ├── install-sho.sh
│   └── verify.sh
├── Brewfile
└── README.md
````

- shell startup hooks for zsh and bash
- a root-level `/develop` workspace, owned by the cur user

## Bootstrap

```sh
./scripts/bootstrap-macos.sh
```

The script is idempotent and safe to re-run. It updates only the managed block marked `my-machine` in shell rc files.

## Configuration

Override defaults with environment variables:

```sh
DEV_ROOT=/develop OMP_INSTALL_MODE=binary ./scripts/bootstrap-macos.sh
```

- `DEV_ROOT`: workspace directory to create. Default: `/develop`.
- `OMP_INSTALL_MODE`: `source`, `binary`, or empty for Oh My Pi installer default. Default: empty.
- `OMP_REF`: optional Oh My Pi tag/branch/commit.

## Files

- `Brewfile`: Homebrew packages for the snapshot.
- `bin/sho`: portable Python tree command.
- `scripts/bootstrap-macos.sh`: full machine setup.
- `scripts/install-sho.sh`: installs `sho` and shell hooks only.
- `scripts/verify.sh`: local validation for this repository.
