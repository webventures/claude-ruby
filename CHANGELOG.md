## [0.4.3] - 2026-12-04
- Corrected the deprecation notices to name the official `anthropic` gem and marked this client as deprecated in its RubyGems summary.
- Disabled redirects on authenticated requests, restricted response parsing to JSON, and hid the API key from client inspection.
- Reject custom endpoint options that earlier versions silently ignored. The default Anthropic endpoint is unchanged.
- Raised the minimum HTTParty version to 0.24.0.

## [0.4.2] - 2026-01-19
- Added deprecation warning

## [0.4.1] - 2024-11-06
- Added the latest Claude models

## [0.4.0] - 2024-07-09
- Refactored model constants into a separate Model module
- Support custom endpoints
- Allow timeout to be specified

## [0.3.1] - 2024-06-29
- Updated documentation
 
## [0.3.0] - 2024-06-29

- Added constants for the main Claude models
- Added default user_message payload
- Added parse_response method

## [0.2.1] - 2024-03-24

- Fixed dependencies

## [0.2.0] - 2024-03-24

- Changed to use httparty

## [0.1.1] - 2024-03-10

- Initial release
