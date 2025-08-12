# Changelog

## [Unreleased]

## [0.1.0] - 2025-08-12

- Initial release with LangSmith integration for Rails applications

### Added
- Tracing Generator: Adds middleware, service concerns, and job concerns for request tracing
- Buffer Generator: Creates migration, model, job, and rake tasks for local buffering of traces
- Evals Generator: Adds evaluation framework with datasets, checks, and targets
- CI Generator: GitHub Actions workflow for evaluation in CI
- Privacy Generator: Custom redaction for PII with configuration
- Demo Generator: Sample chat application with LangSmith tracing
- Comprehensive test suite for all generators
- Detailed documentation for all features in README.md
- Integration with the langsmithrb gem (v0.1.0) for LangSmith tracing
- Added Rails generator for easy setup
- Added automatic tracing of LLM operations in Rails applications
- Simplified configuration via environment variables

### Changed
- Improved configuration loading from YAML with environment-specific settings
- Enhanced PII redaction with extensible patterns, allowlists, and custom hooks
