# KaiyouGit: notes for agents and contributors

Swift 6 package: in-process git (libgit2 + libssh2 + OpenSSL, ssh only) for iOS 17 and macOS 14. README.md says what it does; `Sources/KaiyouGit/KaiyouGit.docc/BuildAndRelease.md` covers build, CI, release and recovery.

## Commands

    Scripts/build-xcframework.sh     # several minutes; output in build/CLibGit2.xcframework
    KAIYOUGIT_LOCAL_XCFRAMEWORK=build/CLibGit2.xcframework swift test
    KAIYOUGIT_LOCAL_XCFRAMEWORK=build/CLibGit2.xcframework xcodebuild test -scheme KaiyouGit -destination 'platform=iOS Simulator,name=<an iPad simulator>'
    swiftformat --lint . && swiftlint lint --strict
    bash Scripts/test-check-notices.sh && bash Scripts/test-release-scripts.sh
    Scripts/install-git-hooks.sh     # once per clone: the public-tree pre-commit check

The variable must be a path relative to the package root. Without it the package uses the released `CLibGit2.xcframework` that `Package.swift`'s `url:` and `checksum:` name (v0.1.0 today), not your local build.

## Rules that are easy to break

- Every libgit2 call runs on the repository's own serial executor and never awaits while it uses `handle`. Local methods are non-async actor methods (callers `await`); network methods are async.
- Free every libgit2 object on every path (`defer`). An empty `git_strarray` means "everything" to libgit2, so guard empty path lists.
- Every public symbol has a `///` comment and none exposes a libgit2 type. A `func` with no modifier inside a `public extension` is public: write `internal` or `private`.
- SwiftLint caps a type body at 250 lines and `swiftlint:disable` is not used: put new code in a new file. Xcode 26.6 (the CI runner) crashed on a typed-throws closure inside `withCString`: have the closure return the code and `check` it afterwards.
- Path arguments go through `CStrings(pathspec:)` and `normalizePath`; libgit2's own handling of `.` and `./x` is wrong for diffs.
- ssh only: https URLs throw `.unsupportedTransport`. There is no "trust any host" option and none must be added.

## Tests

- Tests build their own small repositories (`Fixtures`); CI never touches the network. Live ssh tests are gated on the `KAIYOUGIT_SSH_TEST_*` variables and run by hand with a throwaway read-only deploy key that is deleted afterwards.
- Compare behaviour with the real git CLI in macOS-only tests (`Fixtures.git`, hermetic config) rather than with hand-written expectations.
- Write the failing test first.

## Releasing and the public tree

- Releases come only from `.github/workflows/release.yml` (dry run first). Never edit the `url:` and `checksum:` lines of `Package.swift` by hand.
- Keep the tree free of private names, personal paths, device identifiers and key material (`Scripts/pre-commit.sh` blocks personal paths, your user name, UDIDs, private keys and common tokens; private names it cannot know). `THIRD_PARTY_NOTICES.md` holds upstream licence texts verbatim: do not edit them.
