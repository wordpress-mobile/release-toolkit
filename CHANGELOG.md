# Release Toolkit CHANGELOG

---

## Trunk

### Breaking Changes

_None_

### New Features

- Add `delete_from_s3` action to delete objects from an S3 bucket, complementing the existing `upload_to_s3` action. Supports single-key deletion, bulk deletion by prefix, age-based filtering via `older_than_days`, and a `dry_run` mode. [#xxx]

### Bug Fixes

_None_

### Internal Changes

_None_

## 15.4.2

### Bug Fixes

- Fix `upload_build_to_apps_cdn` failing with `Encoding::CompatibilityError` when `release_notes` (or another text field) contains non-ASCII characters. [#793]

### Internal Changes

- Move `rmagick` to a `screenshots` Bundler group so contributors can skip it with `BUNDLE_WITHOUT=screenshots`. [#795]

## 15.4.1

### Bug Fixes

- Fix `get_prs_between_tags` failing with a 422 unless `configuration_file_path` is set, a regression in 15.3.0. [#787]

## 15.4.0

### New Features

- `macos_verify_code_signing` can now verify bare Mach-O binaries. [#782]
- `macos_verify_code_signing` has a new `verify_hardened_runtime` option to check that app bundles and bare binaries are signed with the hardened runtime. [#782]

### Internal Changes

- Update Addressable, Active Support, and Nokogiri to patched versions, and require Nokogiri 1.19.5 or newer for consumers of the gem. [#785]

## 15.3.0

### New Features

- Add `generate_release_notes_file` to write generated GitHub notes into a `RELEASE-NOTES.txt` or Markdown `CHANGELOG.md` version section in existing release lanes. [#776]

### Bug Fixes

- Pass the configured release notes path to GitHub using the expected `configuration_file_path` parameter. [#776]

## 15.2.0

### New Features

- Add `macos_sign_update` for Sparkle archive signing and optional `ed_signature` metadata to `upload_build_to_apps_cdn`. [#778]

## 15.1.0

### New Features

- Add an opt-in `fail_on_error` mode to translation download actions so GlotPress request and response errors fail CI jobs. [#771]

### Bug Fixes

- Bump `fastlane` to `~> 2.240` to require `rubyzip >= 3.4.0`, fixing CVE-2026-85396 / GHSA-47m2-wp7j-p9vc. [#775]

## 15.0.0

### Breaking Changes

- The `ios_build_preflight` and `android_build_preflight` actions have been removed. [#773]
- `EnvManager` now populates the process `ENV` from the loaded `.env` file by default [#723].

### New Features

- `get_prs_between_tags` now accepts a `fail_on_error:` parameter. [#772]

## 14.11.3

### Bug Fixes

- `GitHelper.delete_remote_branch_if_exists!` now detects branches directly on the remote instead of requiring a local remote-tracking ref. [#769]

### Internal Changes

Update the `Dangerfile`'s message about PR reviewers to suggest `apps-infra-tooling` team instead of `apps-infrastructure`. [#761]

## 14.11.2

### Bug Fixes

- `publish_github_release` now publishes the most recently created GitHub Release when several share the same name, instead of whichever one the GitHub API happened to list first. It also warns when it finds more than one match, or when the release it publishes turns out to have been published already. The tag-based release lookup used by `upload_github_release_assets` is deterministic too, preferring the published release that owns the tag, and falling back to the most recently created draft when no published release claims it. [#763]

### Internal Changes

- Run the `GitHelper` git-lfs specs against a sandboxed `GIT_CONFIG_GLOBAL` so they no longer remove the `[filter "lfs"]` section from the developer's global git config. [#762]

## 14.11.1

### Bug Fixes

- `create_github_release` no longer crashes with `FrozenError` when the optional `release_notes_file_path` is omitted. [#759]

## 14.11.0

### New Features

- New `macos_verify_code_signing` action, asserting that macOS artifacts are signed, signed by the expected authority, accepted by Gatekeeper, and have a notarization ticket stapled to them. Handles `.app` bundles and `.dmg` disk images, picking the checks that apply to each. [#757]

### Bug Fixes

- `StringsFileValidationHelper.find_duplicated_keys` now parses unquoted keys/values and inter-token comments, matching the grammar `plutil` accepts, instead of raising `Invalid character`. This lets `ios_lint_localizations`' `check_duplicate_keys` work on `InfoPlist.strings`-style files. [#741]
- `ios_lint_localizations`' `check_duplicate_keys` now warns and skips, rather than crashing, on a file that parses as a property list but isn't a tokenizable flat `.strings`. [#741]
- `L10nHelper.merge_strings` now prefixes keys via a comment-aware tokenizer, so unquoted keys, unquoted values, and keys behind an inter-token comment are prefixed in the output consistently with the reported keys. [#741]
- Bump `fastlane` to `~> 2.237` to pull in `excon >= 1.5.0`, fixing CVE-2026-54171 / GHSA-48rx-c7pg-q66r. [#754]
- `upload_github_release_assets`: make release lookup more resilient by falling back to GitHub's direct release-by-tag lookup when the releases list does not include the requested release. [#753]

### Internal Changes

- Added regression coverage for `upload_github_release_assets` direct release lookup errors. [#755]
- Centralized `.strings` duplicate-key detection behind `StringsFileValidationHelper.scan_for_duplicate_keys`, returning a `[:scanned | :unsupported_format | :unscannable, payload]` tri-state that callers can map to their own warn-and-skip vs fail-closed policy. [#741]
- `L10nHelper.strings_file_type` and `StringsFileValidationHelper.scan_for_duplicate_keys` accept `assume_valid:` to skip a redundant `plutil -lint` when the caller has already parsed the file. [#741]
- Bumped development Ruby version to 3.4.9 [#729]

## 14.10.0

### New Features

- `android_prune_orphaned_translations` action: removes `<string>`, `<string-array>` and `<plurals>` entries from `values-*/strings.xml` whose keys are not declared in the source `values/strings.xml` optionally unioned with `additional_source_strings_paths`. [#734]

### Bug Fixes

- Bump `faraday` and `nokogiri` to address security vulnerabilities. [#749]
- Bump `concurrent-ruby` to address CVE-2026-54904 / GHSA-h8w8-99g7-qmvj. [#751]

## 14.9.0

### New Features

- `upload_github_release_assets` action: uploads assets on an existing GitHub release without disturbing unrelated assets. If assets exists already, it replaces them. [#743]

## 14.8.0

### New Features

- `find_or_create_pull_request` action: returns the URL of the open Pull Request for a head branch, creating one only if none exists yet. [#733]
- `ContinuousBuildCodeFormatter`: derives an Android Play Store `versionCode` for a "continuous trunk" release model as `(major * 10 + minor) * 10^build_digits + build_number` (default `build_digits: 6`). [#735]

## 14.7.0

### New Features

- Added new `update_apps_cdn_build_metadata` action to update metadata (e.g. visibility) of one or more existing builds on the Apps CDN without re-uploading the files, via the dedicated `/wpcom/v2/sites/{site_id}/a8c-cdn/builds/{post_id}` endpoint. Accepts an array of `post_ids`. This enables a two-phase release flow: upload builds as Internal first, then flip to External at publish time. [#701]

### Bug Fixes

- `openai_ask`: avoid logging sensitive tool diagnostics and refuse to execute additional tool calls after `max_tool_iterations`. [#719]
- Bump the `fastlane` floor to `~> 2.235` to pull in `jwt >= 3.2.0`, fixing [GHSA-c32j-vqhx-rx3x](https://github.com/advisories/GHSA-c32j-vqhx-rx3x) (ruby-jwt empty-key HMAC bypass). [#728]

### Internal Changes

- `openai_ask`: validate named function tools, default to `gpt-4.1`, use `max_completion_tokens`, and opt out of OpenAI request storage. [#719]
- Configure Dependabot to update Ruby dependencies daily, grouping minor/patch bumps under `ruby-minor-and-patch`. [#724]

## 14.6.0

### New Features

- `upload_build_to_apps_cdn`: Update the list of valid values for `platform` to add support for `Linux - x64` and `Linux - ARM64`. [#720]

## 14.5.0

### New Features

- `openai_ask`: support OpenAI tool-use (function calling) and model overrides. New optional parameters: `tools`, `tool_handlers`, and `max_tool_iterations` enable a multi-turn loop where the model invokes locally-defined tools and receives `role: tool` results until it produces a plain text response or hits the iteration cap; `model` overrides the previously hardcoded `gpt-4o`. Exceptions raised inside a handler are surfaced back to the model as structured `{ error:, exception: }` tool results rather than crashing the lane. [#716]

## 14.4.1

### Bug Fixes

- Bump the floor of the `nokogiri` dependency to `>= 1.19.3` to pull in the fix for [GHSA-c4rq-3m3g-8wgx](https://github.com/sparklemotion/nokogiri/security/advisories/GHSA-c4rq-3m3g-8wgx) (CSS selector ReDoS). [#714]

## 14.4.0

### New Features

- Add `Fastlane::Wpmreleasetoolkit::EnvManager` for loading `.env` files and accessing required environment variables with user-friendly error messages. Repos that maintain their own `EnvManager` can switch to this centralized implementation. [#578]

## 14.3.1

### Internal Changes

- Remove `activesupport` as a runtime dependency — replace the only production usage (`deep_dup`) with `Marshal` deep copy — and move it to a dev-only dependency for specs. [#709]
- Update RuboCop configuration: fix obsolete `Naming/PredicateName` cop rename, move permanent style choices from `.rubocop_todo.yml` to `.rubocop.yml`, and fix a `Style/FileOpen` violation. [#709]

## 14.3.0

### New Features

- Added optional `next_version` parameter to `android_update_release_notes` and `ios_update_release_notes` actions, allowing callers to provide the next version directly instead of relying on the built-in calculator that assumes minor version caps at 9. This fixes incorrect version bumps (e.g., 8.9 → 9.0 instead of 8.10) for apps using semantic versioning. [#706]

## 14.2.0

### New Features

- Added optional `name` parameter to `create_github_release` action, allowing a custom release title independent of the git tag. Defaults to `version` for backward compatibility. [#703]

## 14.1.0

### New Features

- Added optional `exclude` parameter to `find_previous_tag` action, mapping to git's `--exclude` flag. This allows skipping beta/pre-release tags when searching for the previous stable release tag [#696]

### Internal Changes

- Enhance `AGENTS.md` with comprehensive project guidance for AI agents. [#692]
- Bumped `faraday` to address security vulnerability. [#689]
- Bumped `nokogiri` to address security vulnerability. [#693]

## 14.0.0

### Breaking Changes

- Generated PO files now have entries sorted **alphabetically by `msgctxt`** for deterministic output. This may affect tests or tooling that depend on a specific entry order. [#684]
- Existing translator comments (`#.` lines) in PO files will be **lost** when regenerating unless explicitly added to the `source_files` parameter. See `MIGRATION.md` for instructions on preserving comments. [#684]

### New Features

- Add `commit_changes` option to `gp_update_metadata_source` to optionally commit changes after updating the PO file. [#684]
- Add support for translator comments in `gp_update_metadata_source` via a new hash format for `source_files` entries: `{ path: 'file.txt', comment: 'translators: ...' }`. Simple string paths are still supported for entries without comments. [#684]

### Internal Changes

- Consolidate PO file update logic on `gp_update_metadata_source` action. [#684]
- Remove legacy `MetadataBlock` classes replaced by the new `PoFileGenerator`. [#684]
- Improved efficiency and refined the logs of the `promo_screenshots` action. [#685]
- Updated minimum Fastlane requirement to 2.231.0. [#685]

### Deprecated

- `an_update_metadata_source` action is deprecated; use `gp_update_metadata_source` instead. The API is unchanged, but generated PO files will have different ordering and comments will be lost unless migrated to use the new comment format. [#684]
- `ios_update_metadata_source` action is deprecated; use `gp_update_metadata_source` with `commit_changes: true` instead. The API is unchanged, but generated PO files will have different ordering and comments will be lost unless migrated to use the new comment format. [#684]

## 13.8.1

### Bug Fixes

- `buildkite_pipeline_upload`: Fix compatibility issues by using POSIX-compliant `.` instead of bash-specific `source` command. [#681]

## 13.8.0

### New Features

- `upload_build_to_apps_cdn`: Add additional Sparkle meta fields `critical_update` and `phased_rollout_interval`. [#673]

### Internal Changes

- Updated CI pipeline (Xcode VM used for builds, ci-toolkit plugin, docker plugin). [#677]

## 13.7.0

### New Features

- `upload_build_to_apps_cdn`: Update the list of valid values for `platform` to add support for `Microsoft Store - x64` and `Windows - x64`. [#672]

## 13.6.0

### New Features

- `upload_build_to_apps_cdn`: Update the list of valid values for `platform` to now support _both_ `x86` and `ARM64` for the `Microsoft Store` and `Windows` platforms. [#669]

### Bug Fixes

- Fix `NoMethodError` (`undefined method 'trigger_action_by_name' for nil:NilClass`) when running `configure_setup`. [#670]

## 13.5.3

### Internal Changes

- Extract GlotPress download and retry logic into a shared `GlotPressDownloader` helper class. [#667]

## 13.5.2

### Bug Fixes

- Fix a bug in `create_release_backmerge_pull_request` when you pass a `intermediate_branch_created_callback` callback but there's ultimately nothing to merge. [#665]

## 13.5.1

### Bug Fixes

- Fix GitHub API search queries to support fine-grained tokens in addition to classic tokens. Fine-grained tokens require explicit `is:issue` or `is:pull-request` qualifiers in search queries. [#663]

## 13.5.0

### New Features

- `upload_build_to_apps_cdn`: Add support for `Microsoft Store` as an allowed value for the `platform` parameter. [#661]

## 13.4.0

### New Features

- Add the possibility to configure in `DerivedBuildCodeFormatter` a versioning prefix instead of always defaulting to 1. [#656]
- Add configurable number of digits in version components in `DerivedBuildCodeFormatter`. [#657]

## 13.3.1

### Bug Fixes

- Fix `can't modify frozen String: "transparent"` and other `FrozenError` crashes in `promo_screenshots_action`. [#653]

## 13.3.0

### New Features

- Update `upload_build_to_apps_cdn` action with newly-added `install_type` and `sha` API parameters. [#651]

## 13.2.0

### New Features

- Introduce `buildkite_add_trigger_step` action, to insert a `trigger:` step in the current pipeline to trigger a child build from the current build. [#648]

## 13.1.2

### Bug Fixes

- `create_release_backmerge_pull_request`: fix the backmerge PR branch validation in CI. [#646]

## 13.1.1

### Bug Fixes

- Fix error in `extract_release_notes_for_version`, avoiding modifying a frozen string. [#644]

## 13.1.0

### New Features

- Make fastlane log actions as collapsible groups in Buildkite. [#638]
- Add `api_url` parameter to `create_release_backmerge_pull_request` to support GitHub Enterprise. Also, updated the code so the intermediate branch tracks its remote branch after pushing. [#641]

### Bug Fixes

- Fix issue in `create_release_backmerge_pull_request` where calling another fastlane action from the `intermediate_branch_created_callback` proc now behaves correctly. [#641]
- Fix an issue where `prototype_build_details_comment` added some unexpected metadata rows in the comment table if we didn't use `firebase_app_distribution` (e.g. for Prototype Builds uploaded to S3 and not using FAD) [#642]

## 13.0.0

### Breaking Changes

- The `prototype_build_details_comment` action now relies on the `lane_context` of `firebase_app_distribution` instead of the one from `appcenter_upload` for the implicit metadata and download URL to use in the comment.
  This is in the context of us moving from App Center (which will be shut down in March 2025) to Firebase App Distribution as our primary mechanism to distribute prototype builds. [#630]

### New Features

- Introduce `upload_build_to_apps_cdn` action to upload a build binary to the Apps CDN. [#636]

## 12.5.0

### New Features

- The `ios_lint_localizations` action now accepts a `fail_on_strings_not_in_base_language` parameter (defaulting to `true`) to control whether to report violations when finding strings in translations that are not present in the base language. [#631]

### Internal Changes

- The library now uses immutable literals, via `# frozen_strings_literal: true`. This may result in runtime issues that we will address ASAP once discovered. [#626]

## 12.4.0

### New Features

- Introduce new `openai_ask` action to get responses to a prompt/question from OpenAI API. [#621]
- Allow `extract_release_notes_for_version` to return the extracted release notes without saving to a file. [#623]

### Bug Fixes

- Remove period from "Update draft release notes..." commit message. [#622]

## 12.3.4

### Bug Fixes

- `DateVersionCalculator`: move next year calculation decision to the clients. [#619]

### Internal Changes

- Remove Danger check for milestones, as we don't really use GitHub milestones in this repo. [#617]

## 12.3.3

### Bug Fixes

- Fix `check_fonts_installed` step in `create_promo_screenshots`. [#615]
- Fix broken `draw_text_to_canvas` method for `create_promo_screenshots`. [#614]

## 12.3.2

### Bug Fixes

- Fix bug in `configure_apply` that could happen if run on a user machine that hasn't yet `git-pull` the latest commits from `~/.mobile-secrets` to a commit _after_ the new encryption key had been pushed. [#612]

## 12.3.1

### Bug Fixes

- Fix issue with post-processing of PR urls in the body of GitHub releases created via `create_github_release`. [#610]

## 12.3.0

### New Features

- `buildkite_pipeline_upload`: prepend `.buildkite/` to the `pipeline_file` parameter to enforce our conventions. [#608]

### Bug Fixes

- `create_release-backmerge_pull_request`: Fix the pre-check logic verifying if a PR is really needed or if there's nothing to backmerge. [#607]

### Internal Changes

- `buildkite_pipeline_upload`: makes sure all values passed in the environment parameter are strings. [#608]

## 12.2.1

### Bug Fixes

- `create_release_backmerge_pull_request` now deletes existing intermediate branches before creating them anew. [#601]

## 12.2.0

### New Features

- Added the `buildkite_pipeline_upload` action to upload a Buildkite pipeline to a running Buildkite build. [#597]

## 12.1.0

### New Features

- `ios_generate_strings_file_from_code` now accepts an `output_encoding:` optional parameter. [#591]
  This is typically useful if you prefer your generated files to be UTF-8 rather than the default UTF-16 that `genstrings` is using.

### Internal Changes

- Added the handling of remote to `GitHelper::point_to_same_commit?` [#590]

## 12.0.0

### Breaking Changes

- Removed `build_gradle_path` parameter from `android_current_branch_is_hotfix`. [#579]
- Deleted `Fastlane::Helper::Android::GitHelper` and `Fastlane::Helper::Ios::GitHelper`. [#580]
- Renamed `create_release` to `create_github_release` for consistency. [#585, #588]
- Deleted the following deprecated actions: [#577, #579, #580, #586]
    - `android_betabuild_prechecks`
    - `android_build_prechecks`
    - `android_bump_version_beta`
    - `android_bump_version_final_release`
    - `android_bump_version_hotfix`
    - `android_bump_version_release`
    - `android_codefreeze_prechecks`
    - `android_completecodefreeze_prechecks`
    - `android_finalize_prechecks`
    - `android_get_alpha_version`
    - `android_get_app_version`
    - `android_get_release_version`
    - `android_hotfix_prechecks`
    - `android_tag_build`
    - `ios_betabuild_prechecks`
    - `ios_build_prechecks`
    - `ios_bump_version_beta`
    - `ios_bump_version_hotfix`
    - `ios_bump_version_release`
    - `ios_codefreeze_prechecks`
    - `ios_completecodefreeze_prechecks`
    - `ios_current_branch_is_hotfix`
    - `ios_finalize_prechecks`
    - `ios_get_app_version`
    - `ios_get_build_number`
    - `ios_get_build_version`
    - `ios_hotfix_prechecks`
    - `ios_tag_build`
    - `ios_validate_ci_build`

### New Features

- Added the `publish_github_release` action to publish existing GitHub draft releases. [#585]

### Bug Fixes

- Fix `create_release_backmerge_pull_request` error when creating a backmerge to a branch not yet fetched locally. [#587]

### Internal Changes

- Update gems used internally & remove upper bound on `nokogiri` from the `.gemspec`. [#583]

### Internal Changes

- Updated our internal Ruby dependencies. [#582]

## 11.1.0

### New Features

- Added the action `create_release_backmerge_pull_request` to facilitate the creation of Pull Requests merging a release branch back to the main branch or currently ongoing releases [#570]

## 11.0.3

### Bug Fixes

- Fix `android_download_translation` issues reported in #569 [#571]
   - add post-processing of `plurals` nodes too.
   - detect and fix `\@string/` references escaped in GlotPress exports.
   - replicate all XML attributes (and xmlns) present in `values/string.xml` on the corresponding nodes in the translated XML.

## 11.0.2

### New Features

- `buildkite_trigger_build` now returns the web URL of the Buildkite build it scheduled [#564]

### Internal Changes

- Bump `yard` from `0.9.34` to `0.9.36` [#554]
- Bump `nokogiri` from `1.16.2` to `1.16.5` [#566]
- Bump `rexml` from `3.2.6` to `3.2.8` [#566]

## 11.0.1

### Bug Fixes

- Fixed the `android_download_translations` action by correctly calling Fastlane's `git_submodule_update` action [#561]

## 11.0.0

### Breaking Changes

- Make `ios_check_beta_deps` use the `Podfile.lock` instead of `Podfile` for its detection, and also be able to detect Pods referenced by commits and branches.
  If your `Fastfile` called this action with an explicit `podfile: …` argument, you'll have to update the call to use `lockfile:` instead (or rely on defaults). [#557]

## 10.0.0

### Breaking Changes

- Upgraded the minimum required Ruby version to `3.2.2`. [#517]
- Removed the old `setbranchprotection` and `removebranchprotection` backwards-compatiblity stubs for the now-renamed `set_branch_protection` and `remove_branch_protection` actions. [#549]
- Renamed `setfrozentag` action to `set_milestone_frozen_marker`. [#548]
- Removed the `ios_clear_intermediate_tags` action, which has been deprecated for a while. [#549]
- Removed the `has_alpha_version` option from several actions and helper methods. It has already been deprecated for many versions. [#550]
- Removed the `project_name` and `project_root_folder` options from several actions. [#550]
- Renamed `update_pull_requests_milestone` to `update_assigned_milestone` and make it handle GitHub issues as well as PRs. [#547]

### Bug Fixes

- Fixed `comment_on_pr` to allow first paragraph of the comment to still be interpreted as Markdown. [#544]

### Internal Changes

- Added a deprecation notice to the `GitHelper.ensure_on_branch!` method [#531]
- Added a deprecation notice to the `GitHelper.update_submodules` method [#531]
- Update `nokogiri`, `mini_portile2`, and `rmagick` [#546]

## 9.4.0

### New Features

- Added `update_pull_requests_milestone` action, to move all still-opened PRs of a given milestone to another milestone. [#539]

### Internal Changes

- Moves the mac-based parts of CI over to Apple Silicon. [#541]

## 9.3.1

### Bug Fixes

- Updated QRCode generated images (for Prototype Build) to use https://goqr.me/api as a replacement to the now-discontinued Google service. [#537]

## 9.3.0

### New Features

- Added optional `has_alpha_version` config item to actions that previously used the `HAS_ALPHA_VERSION` environment variable [#522]
- Added a versioning method to check if a release is a hotfix [#530]

### Internal Changes

- Added deprecation notices to any actions or methods using the `HAS_ALPHA_VERSION` environment variable [#522]
- Use SwiftGen 6.6.2 to address an Apple Silicon CI issue [#534]

## 9.2.0

### New Features

- Added optional `build_gradle_path` and `version_properties_path` config items to actions that previously used the `PROJECT_ROOT_FOLDER` environment variable [#519]

### Internal Changes

- Added deprecation notices to any actions or methods using the `PROJECT_ROOT_FOLDER` environment variable [#519]
- Added deprecation notices to any actions or methods using the `PROJECT_NAME` environment variable [#519]

## 9.1.0

### New Features

- Adds `AppVersion` and `BuildCode` models that can be used by version actions. [#512]
- Adds calculator and formatter classes that can be used with the `AppVersion` and `BuildCode` models. [#512]
- Renamed `addbranchprotection` to `set_branch_protection`, and allow it to provide additional optional protection
   settings to set/update on the target branch (like `lock_branch`, `required_ci_checks`, etc).
   The `addbranchprotection` action name still exists for backward compatibility for now (with a deprecation notice),
   but it will be removed in a future major release. [#513]
- Renamed `removebranchprotection` to `remove_branch_protection`.
   The `removebranchprotection` action name still exists for now for backward compatibility (with a deprecation notice),
   but it will be removed in a future major release. [#513]
- Added `copy_branch_protection` action to replicate the branch protection settings of one branch onto another. [#513]

## 9.0.1

### Bug Fixes

- Fix metadata `po` generation for iOS projects removing the final `\n`. [#498]

## 9.0.0

### Breaking Changes

_See the [`MIGRATION.md`](MIGRATION.md) file for more detailed instructions and options to handle those breaking changes._

- Add the `public_version_xcconfig_file` parameter to the `ios_get_app_version` action to replace the need for an environment variable. [#445]
- Remove the `ios_localize_project` and `ios_update_metadata` actions. [#447]
- Remove the `skip_deliver` parameter from `ios_bump_version_hotfix` and `ios_bump_version_release` actions. [#450]
- Remove the `get_prs_list` action, as its was obsolete (and not used by any client project anymore). [#505]

### New Features

- Adds `if_exists` parameter to `upload_to_s3` action, with possible values `:skip`, `:fail`, and `:replace`. [#495]
- The `create_release` action now prints and returns the URL of the created GitHub Release. [#503]
- Removes `bigdecimal` dependency. [#504] [#507]
- Supports Ruby 3. [#492, #493, #497, and #504]
- Add `find_previous_tag` and `get_prs_between_tags` actions. [#505]

### Bug Fixes

- Prevent using non-integer `version_code` values for Android hotfixes [#167]

### Internal Changes

- Updates `octokit` to `6.1.1`, `danger` to `9.3.1` and `buildkite-test_collector` to `2.3.1`. [#491]
- Fix issue with gems cache on CI when testing against Ruby `3.2.2`. [#506]

## 8.1.0

### New Features

- Adds auto_retry option to `gp_downloadmetadata_action`. [#474]

## 8.0.1

### Bug Fixes

- Revert the `gp_downloadmetadata_action` `locales` item type from `type: Hash` to `is_string: false`. [#478]

## 8.0.0

### Breaking Changes

- Remove git push commands after creating a new commit or branch. [#472] See `MIGRATION.md` for instructions.

## 7.1.2

### Bug Fixes

- Revert the `gp_downloadmetadata_action` `locales` item type from `type: Hash` to `is_string: false`. [#480]

## 7.1.1

### Internal Changes

- Remove `rubygems_mfa_required` from the `gemspec`. [#475]

## 7.1.0

### New Features

- Add `ios_get_build_number` action to get the current build number from an `xcconfig` file. [#458]


### Internal Changes

- Add "Mobile Secrets" to `configure_update` current branch message to clarify which repo it's referring to. [#455]
- `buildkite_trigger_build` now prints the web URL of the newly scheduled build, to allow you to easily open it via cmd-click. [#460]
- Add the branch information to the 'This is not a release branch' error that's thrown from complete code freeze lane. [#461]
- Update `octokit` to `5.6.1` This is a major version bump from version `4.18`, but is not a breaking change for the Release Toolkit because it doesn't change any public APIs for clients. [#464]
- Update `danger` to `9.3.0`. This is an internal-only change and is not a breaking change for clients. [#464]
- Replace `rspec-buildkite-analytics` with `buildkite-test_collector` (Buildkite renamed the gem) and update it to `2.2.0`. This is another internal-only change and is not a breaking change for clients. [#465]
- Adds `ignore_pipeline_branch_filters=true` parameter to the API call triggering a Buildkite build [#468]
- Replace all instances of `is_string` with `type` [#469]
- Use `git_branch_name_using_HEAD` instead of `git_branch` so that the return value is not modified by environment variables. This has no impact to our current release flow, that's why it's not in "Breaking changes" section. [#463]
- Deprecate `ios_clear_intermediate_tags` & `ios_final_tag` actions. [#471]

## 7.0.0

### Breaking Changes

- Remove the `skip_glotpress` parameter from the `ios_bump_version_release` action [#443]

### New Features

- Add new `buildkite_annotate` action to add/remove annotations from the current build. [#442]
- Add new `buildkite_metadata` action to set/get metadata from the current build. [#442]
- Add new `prototype_build_details_comment` action to make it easier to generate the HTML comment about Prototype Builds in PRs. [#449]

### Internal Changes

- Updates `activesupport` to `6.1.7.1`, addressing [a security issue](https://github.com/advisories/GHSA-j6gc-792m-qgm2). This is a major version change, but as the dependency is internal-only, it shouldn't be a breaking change for clients. [#441]
- Add the explicit dependency to `xcodeproj (~> 1.22)`, used in this case to replace the previous manual parsing of `.xcconfig` files. [#451]

## 6.3.0

### New Features

- Add Mac support to all `common` actions and any relevant `ios` actions [#439]

## 6.2.0

### New Features

- Add a `is_draft` parameter to the `create_release` action to specify whether the release should be created as a draft. [#433]

### Internal Changes

- Update the CI image used to build this project to use `xcode-14.1`. [#431]

## 6.1.0

### New Features

- Allow `android_firebase_test` to not crash on failure, letting the caller do custom failure handling (e.g. Buildkite Annotations, etc) on their side. [#430]
- `promo_screenshots` now checks that the fonts—referenced via `font-family` in all the stylesheets referenced in the config file—are installed before starting, and prompt to install them if they are not. This check is enabled by default now but can be disabled/skipped if it causes any issue. [#429]
- `promo_screenshots` now supports config files to be written in `YAML` in addition to still supporting `JSON`. [#429]

### Bug Fixes

- Fix deprecation warning in `RMagick` call used by `promo_screenshots` action. [#429]

## 6.0.0

### Breaking Changes

- Removed support for the deprecated `GHHELPER_ACCESS` in favor of `GITHUB_TOKEN` as the default environment variable to set the GitHub API token. [#420]
- The `github_token:` parameter (aka `ConfigItem`)–or using the corresponding `GITHUB_TOKEN` env var to provide it a value–is now mandatory for all Fastlane actions that use the GitHub API. [#420]
- The Fastlane action `comment_on_pr` has the parameter `access_key:` replaced by `github_token:`. [#420]

### New Features

- Allow `upload_to_s3` action to just log instead of crash (using new `skip_if_exists` parameter) when the file already exists in the S3 bucket. [#427]

### Bug Fixes

 - Improve resilience of the `ios_lint_localizations` action to support UTF16 files, and to warn and skip files in XML format when trying to detect duplicate keys on `.strings` files. [#418]
 - Work around GitHub API bug when creating a new milestone, where their interpretation of the milestone's due date sent during API call is incorrect when we cross DST change dates — leading to milestones created after Oct 30 having due dates set on Sunday instead of Monday. [#419]

## 5.6.0

### New Features

- Add `android_create_avd`, `android_launch_emulator` and `android_shutdown_emulator` actions. [#409]

### Internal Changes

- Require Fastlane `~> 2.210` to ensure Xcode 14 compatibility

## 5.5.0

### New Features

- Propose to retry when `gp_downloadmetadata` receives a `429 - Too Many Requests` error. [#406]

### Bug Fixes

- Update the URL used by `gp_downloadmetadata` to prevent consistent `301` responses. [#406]

### Internal Changes

- Remove call to `rake dependencies:pod:clean` from `ios_build_preflight` [#407]

## 5.4.0

### New Features

- Propose to retry when the download of GlotPress translations failed for a locale (especially useful for occurrences of `429 - Too Many Requests` quota limits) [#402]
- Add a `test_targets` parameter to the `android_firebase_test` action to be able to filter the tests to be run. [#403]

## 5.3.0

### New Features

- Add optional `release_notes_file_path` to `ios_update_release_notes` and `android_update_release_notes` [#396]
- Adds support for custom milestone duration [#397]

## 5.2.0

### New Features

- Add `tools:ignore="InconsistentArrays"` to `available_languages.xml` to avoid a linter warning on repos hosting multiple app flavors. [#390]
- Add the ability to provide a custom message for builds triggered via `buildkite_trigger_build` action [#392]

### Bug Fixes

* Fixes milestones being compared as strings instead of integers in `github_helper.get_last_milestone` [#391]

## 5.1.0

### New Features

* Allow using the `BUILDKITE_API_TOKEN` environment variable for the `buildkite_trigger_build` action. [#386]

### Bug Fixes

- Fix metadata length computation logic [[#383](https://github.com/wordpress-mobile/release-toolkit/pull/383)]

## 5.0.0

### Breaking Changes

* Update the version of Ruby required from `2.6.4` to `2.7.4`. [#377]

### New Features

* Introduce new `ios_send_app_size_metrics` and `android_send_app_size_metrics` actions. [#364] [#365]
* Add the ability to run Firebase Test Lab tests. [#355]

### Bug Fixes

_None_

### Internal Changes

_None_

## 4.2.0

### New Features

* The `ios_lint_localizations` action now also checks for duplicated keys in the `.strings` files.
  The behavior is optional via the `check_duplicate_keys` parameter and enabled by default. [#360]

### Bug Fixes

* Update GlotPress `export-translations` requests to avoid rate limiting. [#361] [#362]
* Fix bugs with the shell command in `promo_screenshots_helper`. [#366]

## 4.1.0

### New Features

* Add the option for `an_localize_libs` to provide a `source_id` for each library being merged.
  If provided, that identifier will be added as an `a8c-src-lib` XML attribute to the `<string>` nodes being updated with strings from said library.
  This can be useful to help identify where each string come from in the resulting, merged `strings.xml`. [#351]
* Add the option for `an_localize_libs` to set the `tools:ignore="UnusedResources"` XML attribute for each string being merged from a library. [#354]

### Bug Fixes

* Fix `ios_lint_localizations` action so that it no longer mistakely reports missing keys not yet translated in the other locales' `.strings` as violations. [#353]
* Fix `an_localize_libs` so that it does not move XML nodes around when merging lib strings (and replace them in-place instead). [#358]

### Internal Changes

* Updated the following internal dependencies: [#341]
	* nokogiri (1.12.5) -> (1.13.3)
	* oj (3.13.9) -> (3.13.11)
	* rake-compiler (1.1.1) -> (1.1.9)
* Updated the following public dependency: [#341]
	* buildkit (1.4.5) -> (1.5.0)

## 4.0.0

### Breaking Changes

* Update the API of `ios_merge_strings_files` and `ios_extract_keys_from_strings_files` to support using prefixes for string keys when merging/splitting the files.
  The actions now expect a `Hash` (instead of an `Array`) for the list of files to provide an associated prefix (or `nil` or `''` when none) for each file to merge/split. [#345]

### Bug Fixes

* Improved logs and console output, to avoid `ios_download_strings_files_from_glotpress` to look like it's deadlocked while it takes some time to download all the exports of all the locales, and to avoid the log messages from `ios_extract_keys_from_strings_files` to be misleading. [#344]

## 3.1.0

### New Features

* Introduce new `ios_extract_keys_from_strings_files` action. [#338]
* Add Upload to S3 Action. [#339]

## 3.0.0

### Breaking Changes

* Removes the `drawText` binary from the gem (instead depending on it being installed via `brew`). Because this update can not be safely applied with no side effects, it's considered a breaking change. [#312]
* When doing Git operations, if no branch is provided, we'll use `trunk` as a default instead of `develop` [#335]
* Remove deprecated `android_merge_translators_strings`, `android_update_metadata`, and `ios_merge_translators_strings` actions [#337]

### New Features

* Introduce new `ios_merge_strings_files` action. [#329]
* Introduce new `buildkite_trigger_build` action. [#333]
* Introduce new `ios_download_strings_files_from_glotpress` action. [#331]

### Internal Changes

* Ensure that the `gem push` step only runs on CI if lint, test and danger steps passed before it. [#325]
* Rename internal `Ios::L10nHelper` to `Ios::L10nLinterHelper`. [#328]
* Provide new `run_described_fastlane_action` to run Fastlane actions more thoroughly in unit tests [#330]

## 2.3.0

### New Features

* Added parameter for default/base branch across several actions [#319]

## 2.2.0

### New Features

* Added a new `ios_generate_strings_file_from_code` action to replace the now-deprecated `ios_localize_project` action (and `Scripts/localize.py` script in app repos). [#309, #311]
* Added a `comment_on_pr` action to allow commenting on (and updating comments on) PRs. [#313]
* Added the ability to use the `GITHUB_TOKEN` environment variable for GitHub operations. `GHHELPER_ACCESS` will be deprecated in a future version. [#313]
* Added support for downloading GitHub content for private repositories [#321]

### Bug Fixes

* Fixed the rendering of PR links in the body of GitHub Releases created via the `create_release` action. [#316]
* Fixed a bug introduced in [#313] that caused the GitHub helper not to work [#318]

## 2.1.0

### New Features

* Added a reminder mechanism for when you forgot a prompt was waiting for you in the Terminal. This reminder is [configurable via environment variables](https://github.com/wordpress-mobile/release-toolkit/blob/5c9b79db4bfcb298376fe3e81bc53881795922a5/lib/fastlane/plugin/wpmreleasetoolkit/helper/interactive_prompt_reminder.rb#L3-L22) to change the default delays and optionally opt-in for speaking a voice message in addition to the default beep + dock icon badge. [#302]

### Internal Changes

- Replace CircleCI and GitHub Actions with Buildkite

## 2.0.0

### Breaking Changes

* Updates the keys used for version reads and bumps when using a `version.properties` file in Android. [#298]
* Removed the `app:` parameter (aka `ConfigItem`) from all the Android version-related actions, now that versions are unified for all apps. [#300]

### Bug Fixes

* Strip trailing new lines in single line msgid when generating .po[t] file. [#297]

## 1.4.0

### New Features

* Add option to skip updating `Deliverfile` when creating a new hotfix version (`ios_bump_version_hotfix`) [#287]

### Bug Fixes

* Fixes a bug that was breaking the `promo_screenshots` helper [#276]
* Fix crashes in actions dealing with hotfixes. [#288]

### Internal Changes

* Opt-out from installing platform-specific gems with Bundler [#293]
* Update gems in the repository to fix `addressable` security vulnerability [#294]

## 1.3.1

### Bug Fixes

* Fix crashes introduced in `1.3.0` – incorrect parameters in calls to `get_release_version`. [#283]
* Fix the way versioning is handled for alphas – i.e. `version.properties` is indexed by flavor name, defaulting to `zalpha` for alphas. [#283]
* Fixed an issue in `check_translation_progress` where a wrong evaluation of the progress is possible when there are Waiting string in GlotPress.

## 1.3.0

### New Features

* Support for a `version.properties` to manage app versioning - all existing paths remain intact and new paths are only used when a `version.properties` file is present.
* Add support for providing an `app:` parameter to most versioning-related actions to allow support for multiple apps hosted in a monorepo.
* Supporting the new `version.properties` file also allows for the `HAS_ALPHA_VERSION` variable to be removed as the alpha reference in the properties file will be used going forward.
* Clients adopting the new `version.properties` will need to implement a gradle task named `updateVersionProperties` to update the `version.properties` file.

### Internal Changes

* Some cleanup to how we scope variables in some of our actions

## 1.2.0

### New Features

* Added a `check_translation_progress` action which checks the status of the translations on GlotPress. [#263]

## 1.1.0

### New Features

* New `check_for_toolkit_updates` action, to ensure you are always using the latest version of the release-toolkit plugin. [#269]
* `android_download_translations` action now also auto-substitute hyphens for en-dash when appropriate, to avoid Android Linter violations. [#268]

### Internal Changes

* Updated our rubocop config and fixed some more new/existing violations. [#270]

## 1.0.1

### Internal Changes

* Updated the `gemspec`'s `bundler` and `rubocop` dependencies to fix a publishing warning. [#261]
* Fixed an issue with the `gemspec`'s definition of the `drawText` extension – which prevented the native extension from being built when referencing the toolkit via a version number rather than a tag in your `Gemfile`. [#262]

## 1.0.0

This is our first official release.
