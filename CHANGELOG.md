# Changelog

## [0.4.1](https://github.com/Texarkanine/jekyll-llm-sidecars/compare/v0.4.0...v0.4.1) (2027-01-02)


### Bug Fixes

* stop the build crash when an archive permalink does not end in a slash ([#49](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/49)) ([fe34523](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/fe34523a3033c6fb4f5b94421d7e6479abe583a2))

## [0.4.0](https://github.com/Texarkanine/jekyll-llm-sidecars/compare/v0.3.2...v0.4.0) (2027-01-01)


### ⚠ BREAKING CHANGES

* standardize config keys, front matter, and Ruby API names ([#46](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/46))

### Features

* standardize config keys, front matter, and Ruby API names ([#46](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/46)) ([764016b](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/764016bb3a5352eaa4bd82c76ee0179db670fe92))
* start llms-full.txt pages with H1 sidecar headers and Source URLs ([#44](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/44)) ([53f8f38](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/53f8f383105a2ead5419b570c41c936844d59c3b))


### Bug Fixes

* match plugin links to Jekyll's absolute_url baseurl rules ([#42](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/42)) ([88d27de](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/88d27de77b1e708dd54821725f1e1a4ff3fa9a66))

## [0.3.2](https://github.com/Texarkanine/jekyll-llm-sidecars/compare/v0.3.1...v0.3.2) (2026-12-26)


### Bug Fixes

* **census:** skip documents Jekyll does not write ([#31](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/31)) ([8f8ed48](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/8f8ed4818d277925f950ce62313a3f45ef6ed326))
* Dedupe repeated include_paths labels and warn on config typos ([#36](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/36)) ([04694d1](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/04694d11c8975ac1c8bade711950a381c51500db))
* **docs:** land capstone archive for recent wave of updates ([#39](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/39)) ([7d7501a](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/7d7501aacf88522670564acdc3a2a125769ee9f9))
* raise Jekyll minimum to 4.4.0 and test oldest supported versions ([#33](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/33)) ([d5ec722](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/d5ec7229c911f7e0acb356d4d39ae54ee1749498))
* render excerpt Liquid in llms.txt notes and strip whitespace ([#32](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/32)) ([f6a6b98](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/f6a6b9800c0eda7f43908167bd7851334a92dee0))
* write sidecars at decoded destination paths ([#34](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/34)) ([e93b205](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/e93b20582949fddfd9e9a6e30a34f0a902d9a791))

## [0.3.1](https://github.com/Texarkanine/jekyll-llm-sidecars/compare/v0.3.0...v0.3.1) (2026-12-18)


### Bug Fixes

* **ci:** let the lockfile job commit inside the Ruby image ([#13](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/13)) ([e1e12ef](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/e1e12ef3cbc519d1a12076eb80061fc0a75d4dcc))
* **deps:** Bump addressable from 2.9.0 to 2.10.0 ([#18](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/18)) ([3e627e5](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/3e627e57a016d841725411d4b5361b2484f3c015))

## [0.3.0](https://github.com/Texarkanine/jekyll-llm-sidecars/compare/v0.2.0...v0.3.0) (2026-10-21)


### Features

* start Markdown sidecars with the page title ([#6](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/6)) ([b0c13bd](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/b0c13bd2a7ba145dc3be3f496b78860e16960fb1))

## [0.2.0](https://github.com/Texarkanine/jekyll-llm-sidecars/compare/v0.1.0...v0.2.0) (2026-09-25)


### Features

* add the jekyll-llm-sidecars plugin ([#1](https://github.com/Texarkanine/jekyll-llm-sidecars/issues/1)) ([f0b0e1f](https://github.com/Texarkanine/jekyll-llm-sidecars/commit/f0b0e1f105de08ad64fb60e15e43f3b71064b69c))
