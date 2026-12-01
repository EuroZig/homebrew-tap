# homebrew-tap
Official Homebrew tap for EuroZig projects.

## Usage

```sh
brew tap eurozig/tap
brew trust eurozig/tap
brew install git-native-issuez
```

`brew trust` is needed once: Homebrew refuses to load formulae from a tap you
haven't trusted. To trust only this formula instead of the whole tap, use
`brew trust --formula eurozig/tap/git-native-issuez`.

To build `git-native-issuez` from the latest `main` instead of installing a
release (needs Zig, which Homebrew installs for the build):

```sh
brew install --HEAD git-native-issuez
brew upgrade --fetch-HEAD git-native-issuez   # later, to update
```

## Formulae

| Formula | Description |
| --- | --- |
| [`git-native-issuez`](Formula/git-native-issuez.rb) | [Distributed issue tracking embedded in Git](https://github.com/EuroZig/git-native-issuez), rewritten in Zig. macOS 13+ and Linux. |
