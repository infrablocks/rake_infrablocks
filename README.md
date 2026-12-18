# RakeInfrablocks

Rake tasks which hold a repository to the InfraBlocks standards, so that a
standard is enforced by a check which every repository shares and not by a
copy of its rules in each of them.

It holds the policy only. The tools it runs come from other gems, such as
[rake_arbitre](https://github.com/infrablocks/rake_arbitre).

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'rake_infrablocks'
```

And then execute:

    $ bundle

## Usage

### define_workflow_tasks

Defines `workflows:lint`, which checks the GitHub Actions workflows and the
Dependabot configuration of a repository against the CI standard, and the
`workflows:arbitre:*` tasks which fetch the linter it uses.

```ruby
require 'rake_infrablocks'

RakeInfrablocks.define_workflow_tasks

task check: %i[rubocop workflows:lint]
```

That is all a repository needs. There is nothing to configure and nothing to
install: the task fetches the version of arbitre the standard is written
against into the cache of the user
(`$XDG_CACHE_HOME/rake_infrablocks/arbitre/<version>`, `~/.cache` by default),
so the repository has nothing to ignore either.

| Name        | Description                          | Default                  |
|-------------|--------------------------------------|--------------------------|
| `namespace` | The namespace to nest `workflows` in | none                     |
| `directory` | The repository to lint               | `.`                      |
| `version`   | The version of arbitre to fetch      | the version the gem pins |
| `path`      | Where to keep arbitre                | the cache of the user    |

### workflows:lint

Runs two checks and fails if either reports anything:

1. arbitre, with the configuration this gem ships in
   `lib/rake_infrablocks/workflows/arbitre.yaml`. The configuration is passed on the
   command line, so a `.github/arbitre.yaml` in the repository is not read and
   a repository cannot relax a rule. It enforces, among others: third-party
   actions pinned to a commit SHA with a version comment, only
   `actions/checkout` and `infrablocks/github-actions/asdf_install` as actions,
   `timeout-minutes` on every job, least-privilege `permissions`,
   `persist-credentials: false` on checkout, no event data inside `run:`, only
   the agreed secrets, a Dependabot cooldown of 7 days, scripts of at most 3
   lines and no `continue-on-error`.
2. The structure of the workflows, which arbitre cannot express, asserted from
   `arbitre --export-facts`:

   | Rule                   | Asserts                                                                                                   |
   |------------------------|-----------------------------------------------------------------------------------------------------------|
   | `workflow-files`       | `.github/workflows` holds `pr.yaml` and `main.yaml` and nothing else                                      |
   | `workflow-name`        | they are named `Pull Request` and `Main`                                                                  |
   | `workflow-triggers`    | `pr.yaml` runs on `pull_request` only, `main.yaml` on pushes to `main` only                               |
   | `workflow-concurrency` | no concurrency group for a whole workflow                                                                 |
   | `job-names`            | jobs are `check`, `test`, `build`, `prerelease`, `release` and, in `pr.yaml`, `merge-pull-request`         |
   | `job-needs`            | `prerelease` needs every check job, `release` needs `prerelease`                                          |
   | `job-runner`           | every job runs on `ubuntu-latest`                                                                         |
   | `job-concurrency`      | a queueing group sets `queue: max`; in `main.yaml` no group cancels, and `prerelease` and `release` each have their own |
   | `action-major-tag`     | `actions/*` and `infrablocks/*` actions are pinned to a major tag such as `v4`                            |

Where the standard allows an exception, the workflow says so on the line above:

```yaml
- name: Notify Slack
  if: ${{ !cancelled() }}
  # arbitre ignore=continue-on-error
  continue-on-error: true
  run: ./go "slack:notify[${{ job.status }}]"
```

A job which pushes sets `persist-credentials: true` on its checkout, and a
repository which cannot avoid a registry key marks where it reads it with
`# arbitre ignore=undefined-property`.

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then,
run `./go` to run the checks and the tests.

## Contributing

Bug reports and pull requests are welcome on GitHub at
https://github.com/infrablocks/rake_infrablocks. This project is intended to
be a safe, welcoming space for collaboration, and contributors are expected to
adhere to the [Contributor Covenant](http://contributor-covenant.org) code of
conduct.

## License

The gem is available as open source under the terms of the
[MIT License](http://opensource.org/licenses/MIT).
