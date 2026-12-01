# Architecture

| Entry | Value |
| --- | --- |
| **Recipient** | Developers of images built in the mwaeckerlin family |
| **Date** | 2026-12-01 |
| **Basis** | The Dockerfile, package scripts and publication workflow |
| **Purpose** | How the Alpine build image is assembled, used and published |

## 1. Introduction and Goals

### 1.1 Requirements Overview

`mwaeckerlin/very-base` supplies Alpine and package commands for build stages. A derived build installs packages with `$PKG_INSTALL` and sets file ownership for the runtime user with `$ALLOW_USER`. Its final stage starts from `mwaeckerlin/scratch` and copies only the application and its required libraries. [FEATURES.md](FEATURES.md) lists the supported behaviour.

### 1.2 Quality Goals

| Goal | What it means here |
| --- | --- |
| Current packages | Every build upgrades every package of the [base distribution](#ext-base-distribution) |
| Same users as the runtime | `somebody` and `coder` carry the ids of `mwaeckerlin/scratch`, so files prepared here belong to the runtime user |
| Never in production | The image runs as `root` with a shell and a package manager, and is used in build stages only |

### 1.3 Stakeholders

| Stakeholder | Interest |
| --- | --- |
| Developer of an image | Installs build tools and prepares files in a build stage |
| Maintainer | Keeps the variables equal to those of `mwaeckerlin/scratch` |

## 2. Architecture Constraints

- The users, groups and variables come from `mwaeckerlin/scratch` and are never defined a second time here.
- The image is built through `docker compose build` and published for amd64 and arm64 by the shared workflow of `mwaeckerlin/scratch`.

## 3. Context and Scope

### 3.1 Business Context

![Context](context.svg)

<details>

<summary>PlantUML source</summary>

```plantuml
@startuml context
left to right direction
package "Alpine Linux" {
  component "[[#ext-base-distribution Base distribution]]\nalpine" as alpine
}
package "mwaeckerlin" {
  component "mwaeckerlin/scratch" as scratch
  component "mwaeckerlin/very-base" as verybase
  component "Build stage\nof an image" as stage
  component "Final stage\nFROM mwaeckerlin/scratch" as final
}
alpine --> verybase : file system
scratch --> verybase : users, groups,\nvariables
verybase --> stage : FROM
stage --> final : COPY --from
scratch --> final : FROM
@enduml
```

</details>

### 3.2 Technical Context

| Interface | Used by | Content |
| --- | --- | --- |
| `PKG_INSTALL`, `PKG_REMOVE`, `PKG_SEARCH` | `RUN` of a build stage | the `apk` commands |
| `ALLOW_USER` | `RUN` of a build stage | `chown -R` to the runtime user |
| `RUN_USER`, `BUILD_USER`, `RUN_HOME` | build stage | the users of `mwaeckerlin/scratch` |
| Build argument `lang` | derived image | the value of `LANG` |

## 4. Solution Strategy

A first stage takes the [base distribution](#ext-base-distribution) and upgrades every package. The final stage starts from `mwaeckerlin/scratch`, so it inherits every variable, copies the whole file system of the first stage over it and then the users, groups and home directory of `mwaeckerlin/scratch` back on top. `ONBUILD` instructions pass the build argument `lang` to every derived image.

## 5. Building Block View

| Block | Content |
| --- | --- |
| `Dockerfile` | the stage `alpine`, the stage `user` and the final stage with `USER root` and the `ONBUILD` instructions |
| `docker-compose.yml` | the service `very-base`, image `mwaeckerlin/very-base` |
| `tests/config-contract.sh` | the package manager, the users, the variables and the language of a derived image |

## 6. Runtime View

### 6.1 A Build Stage

![Build stage](build-stage.svg)

<details>

<summary>PlantUML source</summary>

```plantuml
@startuml build-stage
participant "Build stage\nFROM mwaeckerlin/very-base" as stage
participant "[[#ext-package-repository Package repository]]" as repo
participant "Final stage\nFROM mwaeckerlin/scratch" as final
stage -> stage : ONBUILD: LANG from the build argument lang
stage -> repo : $PKG_INSTALL build tools
repo --> stage : packages
stage -> stage : build, then $ALLOW_USER /app
final -> stage : COPY --from=build /app /app
@enduml
```

</details>

## 7. Deployment View

The shared workflow `docker-image.yml` of `mwaeckerlin/scratch` builds the image on a native amd64 and a native arm64 runner of the [build service](#ext-build-service), runs `npm test` on each, and joins both into the tags `latest`, `YYYYMMDD`, the version and the version with the date in the [image registry](#ext-registry). The hourly check builds again when the [base distribution](#ext-base-distribution) or `mwaeckerlin/scratch` changed, or when the image is seven days old.

## 8. Cross-cutting Concepts

### 8.1 Security

The image is a build image: it runs as `root` and carries a shell and `apk`. Its role is stated in [README.md](README.md); no final stage of the family starts from it.

### 8.2 Testing

`npm test` runs the docs contract and the config contract; every test is listed in [TESTS.md](TESTS.md).

## 9. Architecture Decisions

| Number | Decision | Reason |
| --- | --- | --- |
| 9.1 | The final stage starts from `mwaeckerlin/scratch` and copies Alpine over it | Every variable of the runtime base is inherited without being written a second time |
| 9.2 | The image stays `root` | A build stage installs packages |

## 10. Quality Requirements

| Requirement | Measured by |
| --- | --- |
| The package manager installs, runs and removes a package | `tests/config-contract.sh` |
| The users and variables equal those of `mwaeckerlin/scratch` | `tests/config-contract.sh` |
| A derived image takes the language from `lang` | `tests/config-contract.sh` |

## 11. Risks and Technical Debt

| Risk | Consequence |
| --- | --- |
| The image is used as a final stage | A production image would run as `root` with a shell |
| A variable of `mwaeckerlin/scratch` changes its name | A `RUN` that names the old one expands to an empty string without an error |

## 12. Glossary

### 12.1 External Functions

| Logical designation | Description | Supplier |
| --- | --- | --- |
| <a id="ext-base-distribution"></a>Base distribution | The Linux file system and its libraries, image `alpine` | Alpine Linux |
| <a id="ext-package-repository"></a>Package repository | The packages `apk` installs | Alpine Linux |
| <a id="ext-registry"></a>Image registry | Stores and serves the published images | Docker Hub, Docker Inc. |
| <a id="ext-build-service"></a>Build service | Runs the workflow on native amd64 and arm64 runners | GitHub Actions, GitHub |

### 12.2 Terms

| Term | Meaning |
| --- | --- |
| <a id="term-build-stage"></a>Build stage | A `FROM … AS` stage of a multi-stage Dockerfile whose result is copied into the final stage |
| <a id="term-runtime-user"></a>Runtime user | `somebody`, the unprivileged user every final stage runs as |
