# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

**Breaking change:** The app now expects to be served over HTTPS (`FORCE_SSL` defaults to `true`): it sends an HSTS header and marks cookies as `Secure`. If you access the app over plain HTTP, set `FORCE_SSL=false`, otherwise you cannot sign in.

### Changed

- Upgrade to Ruby 4.0.
- Upgrade to Tailwind CSS v4. It requires Safari 16.4, Chrome 111, Firefox 128 or newer. If you added your own `app/views/pages/data_privacy.html.haml`, check the classes it uses against the [Tailwind CSS v4 upgrade guide](https://tailwindcss.com/docs/upgrade-guide), for example `shadow-sm` → `shadow-xs`, `rounded-sm` → `rounded-xs` and `outline-none` → `outline-hidden`.
- The app no longer bundles the Inter font and uses Tailwind CSS's default sans-serif font stack, which prefers the system font of your operating system.

### Fixed

- In dark mode, select boxes and text areas (for example the barcode type and the note of a redemption) were white with light text. They now look like the other form fields.

### Removed

- Docker images are no longer published for `linux/arm/v7` (32-bit ARM). If you run the app on 32-bit ARM, you will not get updated images. Images for `linux/amd64` and `linux/arm64` are still available.

## [3.0.0-rc1] - 2025-06-25

**Breaking change:** Images are stored in the `storage` directory relative to the application directory (this would be `/app/storage` within the Docker container). Ensure that this directory is writable for the application and do not forget to back it up. When using Docker, ensure that you mount that directory as a volume.

### Added

- Scan code using camera and autodetect barcode type
- Attach images
- List of gift cards now shows their balance

### Fixed

- Fix editing of gift cards not resetting balance to 0

## [2.1.0] - 2025-06-17

### Added

- Create gift cards and track their balance

## [2.0.0-rc1] - 2024-07-26

### Added

- Search field to search for coupons and loyalty cards
- Notifications when a coupon is soon to expire. Configure them in your user's profile.
- Support for UPC 12 barcodes (same as EAN13 prefixed with a `0`)

### Changed

- You now need to set the `HOST` environment variable to your domain name. For example `coupons.example.com`.
- Many dependency upgrades
