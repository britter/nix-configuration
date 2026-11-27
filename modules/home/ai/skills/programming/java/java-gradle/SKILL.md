---
name: java-gradle
description: |
  Working rules for Gradle builds. Use the wrapper. Ask Gradle for its build
  model instead of guessing. Trust the up-to-date checks and build cache
  instead of forcing reruns. Know where the build declares dependency
  versions. Use when working in any project that has a build.gradle or
  settings.gradle file — building, running tasks, fixing build or test
  failures, or changing dependencies.
---
# Gradle

## Use the wrapper

Run `./gradlew`, never a `gradle` from `PATH`. The wrapper pins the Gradle
version the build was written against, and a different version produces
failures that look like code problems. It downloads its own distribution on
first use, so it works even where Gradle is not installed. If a project has no
wrapper, say so rather than substituting a system-wide version.

## Ask Gradle what it is doing

- `./gradlew tasks --all` and `./gradlew help --task <task>` — what exists and
  what a task accepts.
- `./gradlew :module:dependencies --configuration runtimeClasspath` — the
  resolved dependency graph for one configuration.
- `./gradlew :module:dependencyInsight --dependency <group:artifact>` — why a
  particular version won. This is the answer to nearly every version-conflict
  question.
- `./gradlew properties` — the effective project properties.
- `--stacktrace` and `--info` when a failure is unexplained. Use `--scan`
  for a shareable report when the failure does not reproduce locally.
  `--debug` output is rarely readable.

Gradle prints whether a failure happened during configuration or during task
execution. Note which one before reading further. It narrows the cause
sharply.

## Dependency versions have one home

Find where the build declares versions, and change them there:

- A version catalog at `gradle/libs.versions.toml`, referenced as
  `libs.some.library`.
- A platform or BOM applied with `platform(...)`.
- Convention plugins under `buildSrc/` or an included `build-logic` build. In
  a project that has these, per-module build files are usually the wrong place
  for a change.

Adding a hard-coded version alongside an existing catalog or BOM entry is a
defect even when it builds.

## Test results live in the reports

Gradle truncates the console output. Read
`build/reports/tests/test/index.html` or the XML in
`build/test-results/test/` for the real assertion and stack trace. Iterate on
a single test with
`./gradlew test --tests 'com.example.SomeTest.someMethod'`.

## Trust the up-to-date checks

A task reported as `UP-TO-DATE` or `FROM-CACHE` does not need to run again.
Gradle hashes every task input: sources, classpath, compiler arguments. It
skips or restores the output only when all of them match a previous
successful run. A green incremental build is as trustworthy as a green clean
build.

Do not bypass this to convince yourself a fix works: no `--rerun-tasks`, no
`--no-build-cache`, no `clean` reflex, no deleting `build/` or the Gradle
caches. Those force real work and throw away valid results without making any
answer more true. If a task result surprises you, find out why with `--info`,
a build scan, or `dependencyInsight` instead of forcing a rerun.

When a checker (compiler, error-prone, lint) fails and you fix one file at a
time, expect the next build to surface the next violation. That is incremental
reporting, not a caching problem — keep iterating normally.

## Documentation

- User guide: https://docs.gradle.org/current/userguide/userguide.html
- DSL reference: https://docs.gradle.org/current/dsl/
- Kotlin DSL API: https://docs.gradle.org/current/kotlin-dsl/

Pin the version in the URL (`https://docs.gradle.org/8.14/...`) when the
project is not on the current release. The DSL moves between versions.
