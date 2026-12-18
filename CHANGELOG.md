# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](http://keepachangelog.com)
and this project adheres to
[Semantic Versioning](http://semver.org/spec/v2.0.0.html).

## Unreleased

### Added

* `RakeInfrablocks.define_workflow_tasks`, which defines `workflows:lint`: it
  runs arbitre with the one configuration this gem ships and asserts the
  structural rules of the CI standard which arbitre cannot express (file
  names, workflow names, triggers, job names, runners, job wiring and
  job-level concurrency).
