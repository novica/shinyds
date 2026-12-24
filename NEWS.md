# shinyds 0.8.2

## Bug fixes

* set mobile viewport on pages without Bootstrap ([#105](https://github.com/novica/shinyds/issues/105)) ([5ba200f](https://github.com/novica/shinyds/commit/5ba200f7908ba41c5860f59e1ec5f486c814bea6))

# shinyds 0.8.1

## Bug fixes

* expose toggle group radio roles in markup ([#102](https://github.com/novica/shinyds/issues/102)) ([0a2de47](https://github.com/novica/shinyds/commit/0a2de478d476d522c2cb4ea79a8a19370c5604f2))
* page font and checkbox layout without Bootstrap; add layout example ([#103](https://github.com/novica/shinyds/issues/103)) ([a6028d8](https://github.com/novica/shinyds/commit/a6028d896b4427b55c089b780fd51a433c8eb085))

# shinyds 0.8.0

## New features

* support custom themes in use_designsystemet ([#91](https://github.com/novica/shinyds/issues/91)) ([2e032b5](https://github.com/novica/shinyds/commit/2e032b5f539e81e8202cb882a99be311933daa1f))
* update Designsystemet to 1.25.0 ([#94](https://github.com/novica/shinyds/issues/94)) ([e462ff0](https://github.com/novica/shinyds/commit/e462ff023a8d5ca1c7adcf5e9aac7a1ccdb21dd3))
* update Designsystemet to 1.26.0 ([#99](https://github.com/novica/shinyds/issues/99)) ([d1547de](https://github.com/novica/shinyds/commit/d1547de9cb75e0694668cba6b8236b7e5157999f))


## Bug fixes

* mark selected toggle button with aria-checked ([#98](https://github.com/novica/shinyds/issues/98)) ([7c517f9](https://github.com/novica/shinyds/commit/7c517f9c66ea552f10458fa01dee727878259daa))
* update Designsystemet to 1.24.1 ([#90](https://github.com/novica/shinyds/issues/90)) ([6c7cbcd](https://github.com/novica/shinyds/commit/6c7cbcd3c26d9470405fcb5b75f91ae691afd69d))


## Documentation

* pin the CLI version for custom themes ([#95](https://github.com/novica/shinyds/issues/95)) ([57b2f6e](https://github.com/novica/shinyds/commit/57b2f6ec5798b406348328f83287ffad8cf5f182))

# shinyds 0.7.3

## Bug fixes

* render chips as checkboxes and bind ds_chip_group() ([#85](https://github.com/novica/shinyds/issues/85)) ([1ed1d45](https://github.com/novica/shinyds/commit/1ed1d45a524d2ef67510cdaf5b32235f553e4112))
* update Designsystemet to 1.24.0 ([#83](https://github.com/novica/shinyds/issues/83)) ([2383305](https://github.com/novica/shinyds/commit/2383305d200f22338201e95059be643495e93b18))
* use data-color for alert and validation message variants ([#84](https://github.com/novica/shinyds/issues/84)) ([ee7c9c0](https://github.com/novica/shinyds/commit/ee7c9c0f37677b4c0410e2e25f98cf359fab1f8c))

# shinyds 0.7.2

## Documentation

* add r-universe installation info ([#74](https://github.com/novica/shinyds/issues/74)) ([e044a04](https://github.com/novica/shinyds/commit/e044a04c9503b34e0bef4f0076492c093e2669e5))
* guard bslib examples and quote 'Designsystemet' ([#81](https://github.com/novica/shinyds/issues/81)) ([461ac94](https://github.com/novica/shinyds/commit/461ac9497c7fdd6f42dfc6b6d9b6e3643618fa98))

# shinyds 0.7.1

## Documentation

* add citation files with the CRAN DOI and compare shinyds with shinyreact ([#68](https://github.com/novica/shinyds/issues/68)) ([e538028](https://github.com/novica/shinyds/commit/e53802810772fd4c8fb4a0f258974e55420a8ddc))

# shinyds 0.7.0

## New features

* update Designsystemet to 1.23.0 ([dd17d13](https://github.com/novica/shinyds/commit/dd17d130c3caa20c3b51d2844e221413d68b064a))

# shinyds 0.6.0

## New features

* update Designsystemet to 1.22.0 ([#56](https://github.com/novica/shinyds/issues/56)) ([69dcffa](https://github.com/novica/shinyds/commit/69dcffad48260e0e2f638bf363c92ba102b48eba))

# shinyds 0.5.0

## New features

* update Designsystemet to 1.20.0 ([#53](https://github.com/novica/shinyds/issues/53)) ([50d0b22](https://github.com/novica/shinyds/commit/50d0b22029004419528baab489a4b18f79d242f6))


## Bug fixes

* **chip-group:** report pre-selected chip values on session init ([#49](https://github.com/novica/shinyds/issues/49)) ([f2c7cc4](https://github.com/novica/shinyds/commit/f2c7cc4f61a709d255bfaf5753dff5c335ae7b08))


## Documentation

* correct release-please bump behavior in AGENTS.md ([#51](https://github.com/novica/shinyds/issues/51)) ([e1a778d](https://github.com/novica/shinyds/commit/e1a778dadacf6e342a9060665fc117780ffad561))
* update reactivity-patterns vignette for ds_radio_group() ([#48](https://github.com/novica/shinyds/issues/48)) ([b2025b7](https://github.com/novica/shinyds/commit/b2025b7f851d33edfb0c8087922be67db1e97c96))

# shinyds 0.4.0

## New features

* update Designsystemet to 1.19.1 ([79fd2f5](https://github.com/novica/shinyds/commit/79fd2f5e21a346ee1a8484b9d11812bff2934b34))
* add ds_radio_group() for reactive radio button groups ([79fd2f5](https://github.com/novica/shinyds/commit/79fd2f5e21a346ee1a8484b9d11812bff2934b34))

## Bug fixes

* fire shown.bs.tab for both server-driven and interactive tab switches, so outputs inside a non-default tab no longer stay suspended forever ([79fd2f5](https://github.com/novica/shinyds/commit/79fd2f5e21a346ee1a8484b9d11812bff2934b34))

# shinyds 0.3.0

## New features

* added ds_chip_group() for reactive chip selection ([48513eb](https://github.com/novica/shinyds/commit/48513eb62791794d642d2d1c4741b5281004bff4))

# shinyds 0.2.2

## Bug fixes

* missing css from upstream ([444d2e1](https://github.com/novica/shinyds/commit/444d2e12a76bd422c7e8645cded8b4d356140dca))

# shinyds 0.2.1

## Bug fixes

* no package name in release please config ([f03cb47](https://github.com/novica/shinyds/commit/f03cb4793ee0ff4eb178525996c512ae47d5430f))
* Try to generate standard NEWS.md from CHANGELOG.md ([1af58f4](https://github.com/novica/shinyds/commit/1af58f4fca6d7352b92b2ddb4b237f2c0b0214b7))


## Documentation

* update pkgdown site and worfklow ([#29](https://github.com/novica/shinyds/issues/29)) ([48807c6](https://github.com/novica/shinyds/commit/48807c6ac359d8a203eef80be46bf1132cd042a0))
* Update README.md ([37cf0b7](https://github.com/novica/shinyds/commit/37cf0b7c7e25cd83b799610ef71ce2457edbff6c))

# shinyds 0.2.0

## New features

* Update Designsystemet to 1.15.0 (#19)
* Add tools for auto-update and gh action.

## Documentation

* Add logo based on the official Designsystemet logo (#16)
* Update demo link for Old Faithful.
* Update readme.

# shinyds 0.1.0

Initial release. Shiny wrappers for the Designsystemet component library.
